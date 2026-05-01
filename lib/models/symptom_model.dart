// lib/models/symptom_model.dart
import 'dart:ui';

import 'package:flutter/material.dart';

class SymptomModel {
  final String id;
  final String name;
  final String severity;
  final DateTime date;
  final String? duration;
  final String? notes;
  final bool isActive;

  SymptomModel({
    required this.id,
    required this.name,
    required this.severity,
    required this.date,
    this.duration,
    this.notes,
    this.isActive = true,
  });

  factory SymptomModel.fromJson(Map<String, dynamic> json) {
    return SymptomModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      severity: json['severity'] ?? 'medium',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      duration: json['duration'],
      notes: json['notes'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'severity': severity,
      'date': date.toIso8601String(),
      'duration': duration,
      'notes': notes,
      'is_active': isActive,
    };
  }

  String get severityText {
    switch (severity) {
      case 'mild':
        return 'خفيف';
      case 'medium':
        return 'متوسط';
      case 'severe':
        return 'شديد';
      default:
        return 'متوسط';
    }
  }

  Color get severityColor {
    switch (severity) {
      case 'mild':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'severe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
