import 'package:flutter/foundation.dart';
import 'agent_activity.dart';

class AgentActivityController extends ChangeNotifier {
  static final AgentActivityController _instance =
      AgentActivityController._internal();

  factory AgentActivityController() {
    return _instance;
  }

  AgentActivityController._internal();

  List<AgentActivity> _activities = [];

  List<AgentActivity> get activities => _activities;

  void add(AgentActivity activity) {
    _activities = [..._activities, activity];
    notifyListeners();
  }

  void update(String id, ActivityStatus status, [String? title]) {
    _activities = [
      for (final item in _activities)
        if (item.id == id)
          item.copyWith(status: status, title: title)
        else
          item,
    ];
    notifyListeners();
  }

  void remove(String id) {
    _activities = _activities.where((e) => e.id != id).toList();
    notifyListeners();
  }

  void clear() {
    _activities = [];
    notifyListeners();
  }
}
