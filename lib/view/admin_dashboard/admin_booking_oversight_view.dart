import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AdminBookingOversightView extends StatelessWidget {
  const AdminBookingOversightView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Oversight')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRecoverySimulationCard(context),
            const SizedBox(height: 24),
            Text(
              'Active Booking Timelines',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildBookingTimelineCard(
              context,
              bookingId: '#1029',
              status: 'Provider Arrived',
              timeline: [
                'Created (10:00)',
                'Matched (10:02)',
                'En Route (10:15)',
                'Arrived (10:30)',
              ],
              currentStep: 3,
            ),
            const SizedBox(height: 12),
            _buildBookingTimelineCard(
              context,
              bookingId: '#1030',
              status: 'Finding Fallback Provider',
              timeline: [
                'Created (10:05)',
                'Matched (10:06)',
                'Provider Cancelled (10:20)',
                'Reassigning...',
              ],
              currentStep: 3,
              isAlert: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoverySimulationCard(BuildContext context) {
    return Card(
      color: Colors.orange.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.autorenew, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'AI Recovery Simulation',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.orange),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Booking #1030: Original provider cancelled. Initiating fallback flow.',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Identifying top 3 available providers in 5km radius...',
                  ),
                  Text('2. Checking skill match for "Plumbing"...'),
                  Text('3. Simulating dynamic pricing +10% incentive...'),
                  Text(
                    '4. Auto-dispatching request to "Provider Mike" (98% match).',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fallback flow executed successfully.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Execute Fallback Dispatch'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingTimelineCard(
    BuildContext context, {
    required String bookingId,
    required String status,
    required List<String> timeline,
    required int currentStep,
    bool isAlert = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking $bookingId',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    color: isAlert ? AppColors.error : AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: List.generate(timeline.length, (index) {
                bool isCompleted = index <= currentStep;
                return Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted
                              ? (isAlert && index == currentStep
                                    ? AppColors.error
                                    : AppColors.accent)
                              : Colors.grey[300],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timeline[index],
                        style: const TextStyle(fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
