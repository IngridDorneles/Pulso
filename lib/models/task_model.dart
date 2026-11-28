import '../core/utils/date_helper.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.date,
    required this.createdAt,
    this.isDone = false, // toda tarefa nasce como NÃO concluída
  });

  final String id;
  final String title;
  final DateTime date; // apenas o dia (sem horário)
  final DateTime createdAt;
  final bool isDone;

  TaskModel copyWith({String? title, bool? isDone}) => TaskModel(
        id: id,
        title: title ?? this.title,
        date: date,
        createdAt: createdAt,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'date': DateHelper.key(date),
        'createdAt': createdAt.toIso8601String(),
        'isDone': isDone,
      };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'] as String,
        title: map['title'] as String,
        date: DateHelper.dateOnly(DateTime.parse(map['date'] as String)),
        createdAt: DateTime.parse(map['createdAt'] as String),
        isDone: map['isDone'] as bool? ?? false,
      );
}
