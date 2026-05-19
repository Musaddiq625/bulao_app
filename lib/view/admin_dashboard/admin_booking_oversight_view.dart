import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminBookingOversightView extends StatefulWidget {
  const AdminBookingOversightView({super.key});

  @override
  State<AdminBookingOversightView> createState() => _AdminBookingOversightViewState();
}

class _AdminBookingOversightViewState extends State<AdminBookingOversightView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('bookings')
                  .orderBy('created_at', descending: true)
                  .limit(10)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text('No active bookings to oversee.'),
                  );
                }

                return Column(
                  children: docs.map((doc) {
                    final booking = BookingModel.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
                    return _buildRealBookingTimeline(context, booking);
                  }).toList(),
                );
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealBookingTimeline(BuildContext context, BookingModel booking) {
    int currentStep = 0;
    bool isAlert = booking.status == BookingStatus.cancelled || booking.status == BookingStatus.disputed;
    List<String> timeline = ['Created', 'Confirmed', 'In Progress', 'Completed'];

    switch (booking.status) {
      case BookingStatus.pending:
        currentStep = 0;
        break;
      case BookingStatus.confirmed:
        currentStep = 1;
        break;
      case BookingStatus.inProgress:
        currentStep = 2;
        break;
      case BookingStatus.completed:
        currentStep = 3;
        break;
      case BookingStatus.cancelled:
        currentStep = 1;
        timeline[1] = 'Cancelled';
        break;
      case BookingStatus.disputed:
        currentStep = 3;
        timeline[3] = 'Disputed';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: _buildBookingTimelineCard(
        context,
        bookingId: '#${booking.bookingId.substring(0, 5)}',
        status: booking.status.name.toUpperCase(),
        timeline: timeline,
        currentStep: currentStep,
        isAlert: isAlert,
      ),
    );
  }

  Widget _buildRecoverySimulationCard(BuildContext context) {
    return Card(
      color: Colors.orange.withValues(alpha: 0.1),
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
                  'AI Recovery Engine (Auto-Pilot)',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.orange),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'The system automatically monitors cancelled bookings and attempts background fallback dispatch using the AI orchestrator.',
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
