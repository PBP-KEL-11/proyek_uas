
class ScheduleTask {
  final int id;
  final String plantName;
  final String taskType;
  final String taskTypeLabel;
  final DateTime dueDate;
  bool isCompleted;
  final DateTime? completedAt;

  ScheduleTask({
    required this.id,
    required this.plantName,
    required this.taskType,
    required this.taskTypeLabel,
    required this.dueDate,
    required this.isCompleted,
    this.completedAt,
  });

  factory ScheduleTask.fromJson(Map<String, dynamic> json) {
    return ScheduleTask(
      id: json['id'] as int,
      plantName: json['plant_name'] as String,
      taskType: json['task_type'] as String,
      taskTypeLabel: json['task_type_label'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      isCompleted: json['is_completed'] as bool,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );
  }

  factory ScheduleTask.fromMock({
    required int id,
    required String plantName,
    required String taskType,
    required String taskTypeLabel,
    required bool isCompleted,
  }) {
    return ScheduleTask(
      id: id,
      plantName: plantName,
      taskType: taskType,
      taskTypeLabel: taskTypeLabel,
      dueDate: DateTime.now(),
      isCompleted: isCompleted,
    );
  }
}

class ScheduleMission {
  final String plantName;
  final List<ScheduleTask> tasks;
  final int done;
  final int total;
  final int percent;
  final bool isComplete;

  ScheduleMission({
    required this.plantName,
    required this.tasks,
    required this.done,
    required this.total,
    required this.percent,
    required this.isComplete,
  });

  factory ScheduleMission.fromJson(Map<String, dynamic> json) {
    return ScheduleMission(
      plantName: json['plant_name'] as String,
      tasks: (json['tasks'] as List)
          .map((task) =>
              ScheduleTask.fromJson(task as Map<String, dynamic>))
          .toList(),
      done: json['done'] as int,
      total: json['total'] as int,
      percent: json['percent'] as int,
      isComplete: json['is_complete'] as bool,
    );
  }
}

class TodaySchedule {
  final String today;
  final bool needsPlant;
  final List<ScheduleMission> missions;
  final bool allCompleted;

  TodaySchedule({
    required this.today,
    required this.needsPlant,
    required this.missions,
    required this.allCompleted,
  });

  factory TodaySchedule.fromJson(Map<String, dynamic> json) {
    return TodaySchedule(
      today: json['today'] as String,
      needsPlant: json['needs_plant'] as bool,
      missions: (json['missions'] as List)
          .map((mission) =>
              ScheduleMission.fromJson(mission as Map<String, dynamic>))
          .toList(),
      allCompleted: json['all_completed'] as bool,
    );
  }
}

