import 'package:bulao_app/view_model/cubits/booking/booking_cubit.dart';
import 'package:bulao_app/view_model/cubits/booking/booking_state.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/models/provider_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingView extends StatelessWidget {
  final Map<String, dynamic> args;

  const BookingView({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BookingCubit>(),
      child: _BookingViewView(args: args),
    );
  }
}

class _BookingViewView extends StatefulWidget {
  final Map<String, dynamic> args;

  const _BookingViewView({required this.args});

  @override
  State<_BookingViewView> createState() => _BookingViewViewState();
}

class _BookingViewViewState extends State<_BookingViewView> {
  late final ProviderModel provider;
  late final String timeSlot;
  late final String serviceType;

  @override
  void initState() {
    super.initState();
    provider = widget.args['provider'] as ProviderModel;
    timeSlot = widget.args['time'] as String;
    serviceType = widget.args['service_type'] as String;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: BlocConsumer<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is BookingLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const Center(
                child: CircularProgressIndicator(),
              ),
            );
          } else if (state is BookingSuccess) {
            Navigator.of(context).pop();
            // Rebuild with success UI
          } else if (state is BookingFailure) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is BookingSuccess) {
            return _buildSuccessView(state);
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
              context.read<BookingCubit>().confirmBooking(
                providerId: provider.id,
                providerName: provider.name,
                serviceType: serviceType,
                scheduledTime: timeSlot,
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

  Widget _buildSuccessView(BookingSuccess state) {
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
            Text('Booking ID: ${state.booking.id}'),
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
                data: state.booking.id,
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
