enum ActivityStatus {
  loading,
  completed,
  failed,
}

class AgentActivity {
  final String id;
  final String title;
  final ActivityStatus status;
  final DateTime createdAt;

  const AgentActivity({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
  });

  AgentActivity copyWith({
    String? title,
    ActivityStatus? status,
  }) {
    return AgentActivity(
      id: id,
      title: title ?? this.title,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
