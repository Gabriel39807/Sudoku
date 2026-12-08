import '../../../l10n/catalog/catalog.dart';
enum DifficultyState { unlocked, locked, hidden }

class DifficultyModel {
  final String id;
  final String _name;
  String get name => tr(_name);
  final String _description;
  String get description => tr(_description);
  final DifficultyState state;
  final String? unlockRequirement;
  final String _subtitle;
  String get subtitle => tr(_subtitle);
  final int completedCount;
  final int totalCount;

  const DifficultyModel({
    required this.id,
    required String name,
    required String description,
    required this.state,
    this.unlockRequirement,
    String subtitle = '',
    this.completedCount = 0,
    this.totalCount = 0,
  }) : _name = name, _description = description, _subtitle = subtitle;

  factory DifficultyModel.fromJson(Map<String, dynamic> json) {
    return DifficultyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      state: DifficultyState.values.firstWhere((e) => e.name == json['state']),
      unlockRequirement: json['unlockRequirement'] as String?,
      subtitle: json['subtitle'] as String? ?? '',
      completedCount: json['completedCount'] as int? ?? 0,
      totalCount: json['totalCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': _name,
      'description': _description,
      'state': state.name,
      'unlockRequirement': unlockRequirement,
      'subtitle': _subtitle,
      'completedCount': completedCount,
      'totalCount': totalCount,
    };
  }

  DifficultyModel copyWith({
    String? id,
    String? name,
    String? description,
    DifficultyState? state,
    String? unlockRequirement,
    String? subtitle,
    int? completedCount,
    int? totalCount,
  }) {
    return DifficultyModel(
      id: id ?? this.id,
      name: name ?? _name,
      description: description ?? _description,
      state: state ?? this.state,
      unlockRequirement: unlockRequirement ?? this.unlockRequirement,
      subtitle: subtitle ?? _subtitle,
      completedCount: completedCount ?? this.completedCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}
