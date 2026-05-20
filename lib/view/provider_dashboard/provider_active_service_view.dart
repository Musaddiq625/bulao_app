import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:flutter/material.dart';

class ProviderActiveServiceView extends StatefulWidget {
  const ProviderActiveServiceView({super.key});

  @override
  State<ProviderActiveServiceView> createState() =>
      _ProviderActiveServiceViewState();
}

class _ProviderActiveServiceViewState extends State<ProviderActiveServiceView> {
  int _currentStep = 0;
  final _bookingRepo = BookingRepo();
  final _userRepo = UserRepo();

  final List<String> _steps = [
    'En Route',
    'Arrived',
    'Service Started',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    final bookingId = ModalRoute.of(context)?.settings.arguments as String?;

    if (bookingId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Active Service')),
        body: const Center(child: Text('Invalid Booking ID')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Active Service')),
      body: StreamBuilder<BookingModel?>(
        stream: _bookingRepo.getBookingStream(bookingId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final booking = snapshot.data;
          if (booking == null) {
            return const Center(child: Text('Booking not found.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FutureBuilder(
                  future: _userRepo.getUser(booking.userId),
                  builder: (context, userSnap) {
                    final userName =
                        userSnap.data?.name ??
                        'Customer (${booking.userId.substring(0, 5)})';
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customer: $userName',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text('Service: ${booking.serviceName}'),
                            Text(
                              'Location: ${booking.address.isNotEmpty ? booking.address : '${booking.latitude}, ${booking.longitude}'}',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                _buildTimeline(),
                const SizedBox(height: 32),
                if (_currentStep < _steps.length - 1)
                  ElevatedButton(
                    onPressed: () {
                      HapticsUtils.mediumImpact();
                      setState(() {
                        _currentStep++;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Mark as ${_steps[_currentStep + 1]}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey[400]!,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt, color: Colors.grey),
                              SizedBox(height: 8),
                              Text(
                                'Upload Proof of Work (Optional)',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          HapticsUtils.heavyImpact();
                          await _bookingRepo.updateBookingStatus(
                            bookingId,
                            BookingStatus.completed,
                          );
                          if (context.mounted) {
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.success,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Finish Job',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: List.generate(_steps.length, (index) {
        bool isCompleted = index <= _currentStep;
        bool isCurrent = index == _currentStep;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? AppColors.success : Colors.grey[300],
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
                if (index < _steps.length - 1)
                  Container(
                    width: 2,
                    height: 40,
                    color: index < _currentStep
                        ? AppColors.success
                        : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  _steps[index],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted ? AppColors.textPrimary : Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
