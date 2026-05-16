import 'package:bulao_app/view_model/controllers/booking_controller.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
  late final String timeSlot;
  late final String serviceType;

  @override
  void initState() {
    super.initState();
    provider = widget.args['provider'] as ServiceProviderModel;
    timeSlot = widget.args['time'] as String;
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
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(bookingController.error ?? 'Booking failed'),
                ),
              );
              // Reset status so it doesn't keep showing snackbar on every rebuild
              bookingController.reset();
            });
          }

          if (bookingController.status == BookingUIStatus.success) {
            return _buildSuccessView(bookingController.booking!);
          }

          return _buildConfirmationView(context);
        },
      ),
    );
  }

  Widget _buildConfirmationView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Booking Summary',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Provider: ${provider.name}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Service: $serviceType',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text('Time: $timeSlot', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
          const Spacer(),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              // Parse timeSlot to DateTime if possible, or use current time for demo
              DateTime scheduledAt;
              try {
                scheduledAt = DateTime.parse(timeSlot);
              } catch (e) {
                scheduledAt = DateTime.now().add(const Duration(hours: 2));
              }

              context.read<BookingController>().confirmBooking(
                    providerId: provider.uid,
                    serviceName: serviceType,
                    scheduledAt: scheduledAt,
                  );
            },
            child: const Text(
              'Confirm Booking',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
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
}
