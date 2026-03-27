import 'task.dart';

class Skill {
  final String name;
  double progress;
  final List<Task> tasks;
  
  Skill({required this.name, this.progress = 0.0, List<Task>? tasks}) 
      : tasks = tasks ?? [];
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'progress': progress,
      'tasks': tasks.map((task) => task.toJson()).toList(),
    };
  }
  
  factory Skill.fromJson(Map<String, dynamic> json) {
    final tasksList = (json['tasks'] as List<dynamic>? ?? [])
        .map((taskJson) => Task.fromJson(taskJson))
        .toList();
    return Skill(
      name: json['name'],
      progress: json['progress']?.toDouble() ?? 0.0,
      tasks: tasksList,
    );
  }
  
  double calculateProgress() {
    if (tasks.isEmpty) return progress;
    final completedTasks = tasks.where((task) => task.isCompleted).length;
    return (completedTasks / tasks.length) * 100.0;
  }
}
