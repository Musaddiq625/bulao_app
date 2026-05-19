import 'package:flutter/material.dart';
import 'agent_activity.dart';

class AgentActivityWidget extends StatelessWidget {
  final List<AgentActivity> activities;

  const AgentActivityWidget({
    super.key,
    required this.activities,
  });

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: activities.map((activity) {
          IconData icon;
          Color iconColor;

          switch (activity.status) {
            case ActivityStatus.loading:
              icon = Icons.hourglass_top;
              iconColor = Colors.orange;
              break;
            case ActivityStatus.completed:
              icon = Icons.check_circle;
              iconColor = Colors.green;
              break;
            case ActivityStatus.failed:
              icon = Icons.error;
              iconColor = Colors.red;
              break;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: iconColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    activity.title,
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
