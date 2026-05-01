// lib/models/physio_exercise_model.dart
class PhysioExerciseModel {
  final String id;
  final String name;
  final String description;
  final String bodyPart;
  final String difficulty;
  final int durationSeconds;
  final int reps;
  final int sets;
  final String? videoUrl;
  final String? imageUrl;
  final List<String> instructions;
  final bool isCompleted;

  PhysioExerciseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.bodyPart,
    required this.difficulty,
    required this.durationSeconds,
    required this.reps,
    required this.sets,
    this.videoUrl,
    this.imageUrl,
    required this.instructions,
    this.isCompleted = false,
  });

  factory PhysioExerciseModel.fromJson(Map<String, dynamic> json) {
    return PhysioExerciseModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      bodyPart: json['body_part'] ?? '',
      difficulty: json['difficulty'] ?? 'medium',
      durationSeconds: json['duration_seconds'] ?? 0,
      reps: json['reps'] ?? 0,
      sets: json['sets'] ?? 0,
      videoUrl: json['video_url'],
      imageUrl: json['image_url'],
      instructions: List<String>.from(json['instructions'] ?? []),
      isCompleted: json['is_completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'body_part': bodyPart,
      'difficulty': difficulty,
      'duration_seconds': durationSeconds,
      'reps': reps,
      'sets': sets,
      'video_url': videoUrl,
      'image_url': imageUrl,
      'instructions': instructions,
      'is_completed': isCompleted,
    };
  }
}
