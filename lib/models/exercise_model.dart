// lib/models/exercise_model.dart
import 'package:flutter/material.dart';

class ExerciseModel {
  final String id;
  final String name;
  final String? description;
  final int reps;
  final int sets;
  final int? durationMinutes;
  final String difficulty;
  final int? caloriesBurned;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExerciseModel({
    required this.id,
    required this.name,
    this.description,
    required this.reps,
    required this.sets,
    this.durationMinutes,
    required this.difficulty,
    this.caloriesBurned,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      reps: json['reps'] ?? 0,
      sets: json['sets'] ?? 0,
      durationMinutes: json['duration_minutes'],
      difficulty: json['difficulty'] ?? 'medium',
      caloriesBurned: json['calories_burned'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'reps': reps,
      'sets': sets,
      'duration_minutes': durationMinutes,
      'difficulty': difficulty,
      'calories_burned': caloriesBurned,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper properties
  String get difficultyText {
    switch (difficulty) {
      case 'easy':
        return 'سهل';
      case 'medium':
        return 'متوسط';
      case 'hard':
        return 'صعب';
      default:
        return 'متوسط';
    }
  }

  Color get difficultyColor {
    switch (difficulty) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  // Copy with method for updates
  ExerciseModel copyWith({
    String? id,
    String? name,
    String? description,
    int? reps,
    int? sets,
    int? durationMinutes,
    String? difficulty,
    int? caloriesBurned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      reps: reps ?? this.reps,
      sets: sets ?? this.sets,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
