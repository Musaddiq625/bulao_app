import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:flutter/material.dart';

class ProviderBookingDetailView extends StatefulWidget {
  const ProviderBookingDetailView({super.key});

  @override
  State<ProviderBookingDetailView> createState() => _ProviderBookingDetailViewState();
}

class _ProviderBookingDetailViewState extends State<ProviderBookingDetailView> {
  final _bookingRepo = BookingRepo();
  final _userRepo = UserRepo();

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour)}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    final bookingId = ModalRoute.of(context)?.settings.arguments as String?;

    if (bookingId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: const Center(child: Text('Invalid Booking ID')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailCard(context, booking),
                const SizedBox(height: 24),
                _buildAIReasoningCard(context, booking),
                const SizedBox(height: 32),
                if (booking.status == BookingStatus.confirmed) Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await _bookingRepo.updateBookingStatus(bookingId, BookingStatus.cancelled);
                          if (context.mounted) Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(color: AppColors.error, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await _bookingRepo.updateBookingStatus(bookingId, BookingStatus.inProgress);
                          if (context.mounted) {
                            Navigator.pushNamed(
                              context,
                              RouteConstants.providerActiveService,
                              arguments: bookingId,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Accept & Start',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ) else if (booking.status == BookingStatus.inProgress) 
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            RouteConstants.providerActiveService,
                            arguments: bookingId,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Resume Service',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, BookingModel booking) {
    return FutureBuilder(
      future: _userRepo.getUser(booking.userId),
      builder: (context, userSnapshot) {
         final userName = userSnapshot.data?.name ?? 'Customer (${booking.userId.substring(0, 5)})';
         return Card(
           child: Padding(
             padding: const EdgeInsets.all(16.0),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 _buildDetailRow('Customer', userName),
                 const Divider(),
                 _buildDetailRow('Service', booking.serviceName),
                 const Divider(),
                 _buildDetailRow('Status', booking.status.name.toUpperCase()),
                 const Divider(),
                 _buildDetailRow('Time', _formatDateTime(booking.scheduledAt)),
                 const Divider(),
                 _buildDetailRow('Location', booking.address.isNotEmpty ? booking.address : 'Map Coordinates: ${booking.latitude}, ${booking.longitude}'),
                 const Divider(),
                 _buildDetailRow('Price', 'PKR ${booking.totalPrice.toStringAsFixed(0)}'),
                 if (booking.description.isNotEmpty) ...[
                   const Divider(),
                   _buildDetailRow('Issue', booking.description),
                 ],
               ],
             ),
           ),
         );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIReasoningCard(BuildContext context, BookingModel booking) {
    return Card(
      color: AppColors.secondary.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: AppColors.textPrimary),
                const SizedBox(width: 8),
                Text(
                  'AI Orchestrator Insights',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '• The customer selected you due to your reliable On-Time record for similar jobs.',
            ),
            if (booking.totalPrice > 1000)
              const Text(
                '• Dynamic surge pricing was applied for this booking due to peak demand hour.',
              ),
          ],
        ),
      ),
    );
  }
}
