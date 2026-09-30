class LessonProgress {
  final String lessonId;
  final bool completed;
  final DateTime? completedAt;
  final int timesViewed;
  final int timesPracticed;
  final bool xpAwarded;

  const LessonProgress({
    required this.lessonId,
    this.completed = false,
    this.completedAt,
    this.timesViewed = 0,
    this.timesPracticed = 0,
    this.xpAwarded = false,
  });

  Map<String, dynamic> toJson() => {
    'lessonId': lessonId,
    'completed': completed,
    'completedAt': completedAt?.toIso8601String(),
    'timesViewed': timesViewed,
    'timesPracticed': timesPracticed,
    'xpAwarded': xpAwarded,
  };

  factory LessonProgress.fromJson(Map<String, dynamic> json) => LessonProgress(
    lessonId: json['lessonId'] as String,
    completed: json['completed'] as bool? ?? false,
    completedAt: json['completedAt'] != null
        ? DateTime.parse(json['completedAt'] as String)
        : null,
    timesViewed: json['timesViewed'] as int? ?? 0,
    timesPracticed: json['timesPracticed'] as int? ?? 0,
    xpAwarded: json['xpAwarded'] as bool? ?? false,
  );

  LessonProgress copyWith({
    bool? completed,
    DateTime? completedAt,
    int? timesViewed,
    int? timesPracticed,
    bool? xpAwarded,
  }) =>
      LessonProgress(
        lessonId: lessonId,
        completed: completed ?? this.completed,
        completedAt: completedAt ?? this.completedAt,
        timesViewed: timesViewed ?? this.timesViewed,
        timesPracticed: timesPracticed ?? this.timesPracticed,
        xpAwarded: xpAwarded ?? this.xpAwarded,
      );
}
