import 'package:bulao_app/view_model/controllers/booking_controller.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view/used_dashboard/booking/widgets/availability_slot_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';

class BookingView extends StatelessWidget {
  final Map<String, dynamic> args;

  const BookingView({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return _BookingViewView(args: args);
  }
}

class _BookingViewView extends StatefulWidget {
  final Map<String, dynamic> args;

  const _BookingViewView({required this.args});

  @override
  State<_BookingViewView> createState() => _BookingViewViewState();
}

class _BookingViewViewState extends State<_BookingViewView> {
  late final ServiceProviderModel provider;
  late final String serviceType;
  DateTime? _selectedDate;
  TimeRange? _selectedSlot;

  @override
  void initState() {
    super.initState();
    provider = widget.args['provider'] as ServiceProviderModel;
    serviceType = widget.args['service_type'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: Consumer<BookingController>(
        builder: (context, bookingController, child) {
          if (bookingController.status == BookingUIStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (bookingController.status == BookingUIStatus.failure) {
            final errorMsg = bookingController.error ?? 'Booking failed';
            final isNetworkError =
                errorMsg.contains('SocketException') ||
                errorMsg.contains('network') ||
                errorMsg.contains('offline') ||
                errorMsg.contains('connection');

            if (isNetworkError) {
              return _buildOfflineView(context, errorMsg);
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              ToastUtils.show(context, errorMsg, isError: true);
              bookingController.reset();
            });
          }

          if (bookingController.status == BookingUIStatus.success) {
            return _buildSuccessView(bookingController.booking!);
          }

          return _buildSelectionView(context);
        },
      ),
    );
  }

  Widget _buildSelectionView(BuildContext context) {
    // Determine the day name using intl for localization
    final String dayName = _selectedDate != null
        ? DateFormat(
            'EEEE',
            Localizations.localeOf(context).toString(),
          ).format(_selectedDate!)
        : '';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select Date & Time Slot',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a convenient time for your service.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 24),
              // Glassmorphism Date Picker Card
              _buildDateCard(context),
              const SizedBox(height: 24),

              // Time Slots Section
              Expanded(
                child: _selectedDate == null
                    ? Center(
                        child: Text(
                          'Please select a date first.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : (!provider.isDayEnabled(_selectedDate!.weekday))
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${provider.name} is not available on ${dayName}s.',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _buildSlotList(context),
              ),

              const SizedBox(height: 16),
              // Confirm Button
              AnimatedOpacity(
                opacity: (_selectedDate != null && _selectedSlot != null)
                    ? 1.0
                    : 0.5,
                duration: const Duration(milliseconds: 300),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18.0),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  onPressed: (_selectedDate != null && _selectedSlot != null)
                      ? () {
                          HapticsUtils.heavyImpact();
                          final date = _selectedDate!;
                          final start = _selectedSlot!.start;
                          final scheduledAt = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            start.hour,
                            start.minute,
                          );
                          context.read<BookingController>().confirmBooking(
                            providerId: provider.uid,
                            serviceName: serviceType,
                            scheduledAt: scheduledAt,
                          );
                        }
                      : null,
                  child: const Text(
                    'Confirm Booking',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDate == null
                        ? 'Choose Date'
                        : DateFormat.yMMMMd(
                            Localizations.localeOf(context).toString(),
                          ).format(_selectedDate!),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.calendar_month),
                label: const Text('Select'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  HapticsUtils.lightImpact();
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? now,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 60)),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedDate = picked;
                      _selectedSlot = null; // reset slot selection
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlotList(BuildContext context) {
    final slots = provider.getTimeSlotsForDay(_selectedDate!.weekday);
    return AvailabilitySlotList(
      slots: slots,
      selectedSlot: _selectedSlot,
      onSlotSelected: (slot) {
        setState(() {
          _selectedSlot = slot;
        });
      },
    );
  }

  Widget _buildSuccessView(BookingModel booking) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 24),
            const Text(
              'Booking Confirmed!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Booking ID: ${booking.bookingId}'),
            const SizedBox(height: 32),
            const Text(
              'Scan to Verify Completion',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: QrImageView(
                data: booking.bookingId,
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineView(BuildContext context, String errorMessage) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.8),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.wifi_off,
                        size: 64,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Connection Error',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      errorMessage.contains('SocketException') ||
                              errorMessage.contains('network')
                          ? 'Please check your internet connection and try again.'
                          : errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<BookingController>().reset();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Connection'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
