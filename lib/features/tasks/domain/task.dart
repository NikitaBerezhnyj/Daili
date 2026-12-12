class Task {
  const Task({
    this.id,
    required this.title,
    required this.date,
    this.minute,
    this.done = false,
    this.remind = false,
  });

  final int? id;
  final String title;
  final DateTime date;

  /// Time of day in minutes after midnight.
  final int? minute;
  final bool done;
  final bool remind;

  Task copyWith({bool? done, DateTime? date}) => Task(
    id: id,
    title: title,
    date: date ?? this.date,
    minute: minute,
    done: done ?? this.done,
    remind: remind,
  );
}
