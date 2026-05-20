import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/repo/dispute_repo.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:flutter/material.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';

class ProviderDisputeResponseView extends StatefulWidget {
  const ProviderDisputeResponseView({super.key});

  @override
  State<ProviderDisputeResponseView> createState() =>
      _ProviderDisputeResponseViewState();
}

class _ProviderDisputeResponseViewState
    extends State<ProviderDisputeResponseView> {
  final _disputeRepo = DisputeRepo();
  final _userRepo = UserRepo();
  final _responseController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final disputeId = ModalRoute.of(context)?.settings.arguments as String?;

    if (disputeId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dispute Detail')),
        body: const Center(child: Text('Invalid Dispute ID')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dispute Detail')),
      body: StreamBuilder<DisputeModel?>(
        stream: _disputeRepo.getDisputeStream(disputeId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final dispute = snapshot.data;
          if (dispute == null) {
            return const Center(child: Text('Dispute not found.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDisputeSummary(context, dispute),
                const SizedBox(height: 24),
                if (dispute.status == DisputeStatus.open) ...[
                  Text(
                    'Your Response',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _responseController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText:
                          'Explain what happened from your perspective...',
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_responseController.text.trim().isEmpty) return;
                      HapticsUtils.mediumImpact();
                      // Move to underReview once provider responds
                      await _disputeRepo.updateDisputeStatus(
                        disputeId,
                        DisputeStatus.underReview,
                      );

                      if (context.mounted) {
                        ToastUtils.show(
                          context,
                          'Response submitted. AI is reviewing.',
                        );
                        Navigator.pop(context);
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
                      'Submit Response',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ] else ...[
                  Card(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'This dispute is currently: ${dispute.status.name.toUpperCase()}\n\nResolution: ${dispute.resolution}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisputeSummary(BuildContext context, DisputeModel dispute) {
    return FutureBuilder(
      future: _userRepo.getUser(dispute.userId),
      builder: (context, userSnap) {
        final userName = userSnap.data?.name ?? 'Customer';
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
                      'Dispute #${dispute.uid.substring(0, 5)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        dispute.status.name.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                Text(
                  'Customer: $userName',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Type: ${dispute.type.name}'),
                const SizedBox(height: 8),
                Text(
                  'Complaint: ${dispute.description}',
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }
}
