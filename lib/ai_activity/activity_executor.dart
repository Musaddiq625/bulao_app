import 'agent_activity.dart';
import 'activity_controller.dart';
import 'tool_ui_mapper.dart';

Future<T> executeToolWithActivity<T>({
  required String toolName,
  required Future<T> Function() execution,
  required AgentActivityController controller,
}) async {
  final ui = toolUiMapper[toolName];
  final activityId = DateTime.now().millisecondsSinceEpoch.toString();

  controller.add(
    AgentActivity(
      id: activityId,
      title: ui?.loadingTitle ?? 'Processing...',
      status: ActivityStatus.loading,
      createdAt: DateTime.now(),
    ),
  );

  try {
    final result = await execution();
    controller.update(activityId, ActivityStatus.completed, ui?.completedTitle);

    Future.delayed(
      const Duration(seconds: 3),
      () {
        controller.remove(activityId);
      },
    );

    return result;
  } catch (e) {
    controller.update(activityId, ActivityStatus.failed);

    Future.delayed(
      const Duration(seconds: 4),
      () {
        controller.remove(activityId);
      },
    );

    rethrow;
  }
}
