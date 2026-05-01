// lib/models/vital_signs_model.dart
import 'package:flutter/material.dart' show Color, Colors;

class VitalSignsModel {
  final String id;
  final DateTime date;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final int? heartRate;
  final double? bloodSugar;
  final double? weight;
  final double? height;
  final double? temperature;
  final String? notes;

  VitalSignsModel({
    required this.id,
    required this.date,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.bloodSugar,
    this.weight,
    this.height,
    this.temperature,
    this.notes,
  });

  factory VitalSignsModel.fromJson(Map<String, dynamic> json) {
    return VitalSignsModel(
      id: json['id']?.toString() ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      bloodPressureSystolic: json['blood_pressure_systolic'],
      bloodPressureDiastolic: json['blood_pressure_diastolic'],
      heartRate: json['heart_rate'],
      bloodSugar: json['blood_sugar']?.toDouble(),
      weight: json['weight']?.toDouble(),
      height: json['height']?.toDouble(),
      temperature: json['temperature']?.toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'blood_pressure_systolic': bloodPressureSystolic,
      'blood_pressure_diastolic': bloodPressureDiastolic,
      'heart_rate': heartRate,
      'blood_sugar': bloodSugar,
      'weight': weight,
      'height': height,
      'temperature': temperature,
      'notes': notes,
    };
  }

  // Helper properties
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  String get formattedTime {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String get bloodPressureText {
    if (bloodPressureSystolic != null && bloodPressureDiastolic != null) {
      return '$bloodPressureSystolic/$bloodPressureDiastolic';
    }
    return 'غير مسجل';
  }

  String get heartRateText {
    if (heartRate != null) {
      return '$heartRate نبضة/دقيقة';
    }
    return 'غير مسجل';
  }

  String get bloodSugarText {
    if (bloodSugar != null) {
      return '$bloodSugar mg/dL';
    }
    return 'غير مسجل';
  }

  String get weightText {
    if (weight != null) {
      return '$weight كجم';
    }
    return 'غير مسجل';
  }

  String get heightText {
    if (height != null) {
      return '$height سم';
    }
    return 'غير مسجل';
  }

  String get temperatureText {
    if (temperature != null) {
      return '$temperature °C';
    }
    return 'غير مسجل';
  }

  // Blood pressure status
  String get bloodPressureStatus {
    final sys = bloodPressureSystolic ?? 0;
    if (sys < 120) return 'ممتاز';
    if (sys < 130) return 'طبيعي';
    if (sys < 140) return 'مرتفع قليلاً';
    if (sys < 160) return 'مرتفع';
    return 'مرتفع جداً';
  }

  Color get bloodPressureColor {
    final sys = bloodPressureSystolic ?? 0;
    if (sys < 120) return Colors.green;
    if (sys < 130) return Colors.lightGreen;
    if (sys < 140) return Colors.orange;
    return Colors.red;
  }

  // Heart rate status
  String get heartRateStatus {
    final hr = heartRate ?? 0;
    if (hr >= 60 && hr <= 100) return 'طبيعي';
    if (hr < 60) return 'منخفض';
    return 'مرتفع';
  }

  Color get heartRateColor {
    final hr = heartRate ?? 0;
    if (hr >= 60 && hr <= 100) return Colors.green;
    return Colors.orange;
  }

  // Blood sugar status
  String get bloodSugarStatus {
    final bs = bloodSugar ?? 0;
    if (bs < 100) return 'ممتاز';
    if (bs < 126) return 'طبيعي';
    if (bs < 200) return 'مرتفع';
    return 'مرتفع جداً';
  }

  Color get bloodSugarColor {
    final bs = bloodSugar ?? 0;
    if (bs < 100) return Colors.green;
    if (bs < 126) return Colors.lightGreen;
    if (bs < 200) return Colors.orange;
    return Colors.red;
  }

  // BMI calculation
  double? get bmi {
    if (weight != null && height != null && height! > 0) {
      return weight! / ((height! / 100) * (height! / 100));
    }
    return null;
  }

  String get bmiText {
    final bmiValue = bmi;
    if (bmiValue == null) return 'غير محسوب';
    return bmiValue.toStringAsFixed(1);
  }

  String get bmiStatus {
    final bmiValue = bmi;
    if (bmiValue == null) return 'غير محسوب';
    if (bmiValue < 18.5) return 'نقص وزن';
    if (bmiValue < 25) return 'وزن طبيعي';
    if (bmiValue < 30) return 'زيادة وزن';
    return 'سمنة';
  }

  Color get bmiColor {
    final bmiValue = bmi;
    if (bmiValue == null) return Colors.grey;
    if (bmiValue < 18.5) return Colors.blue;
    if (bmiValue < 25) return Colors.green;
    if (bmiValue < 30) return Colors.orange;
    return Colors.red;
  }

  // Copy with method
  VitalSignsModel copyWith({
    String? id,
    DateTime? date,
    int? bloodPressureSystolic,
    int? bloodPressureDiastolic,
    int? heartRate,
    double? bloodSugar,
    double? weight,
    double? height,
    double? temperature,
    String? notes,
  }) {
    return VitalSignsModel(
      id: id ?? this.id,
      date: date ?? this.date,
      bloodPressureSystolic:
          bloodPressureSystolic ?? this.bloodPressureSystolic,
      bloodPressureDiastolic:
          bloodPressureDiastolic ?? this.bloodPressureDiastolic,
      heartRate: heartRate ?? this.heartRate,
      bloodSugar: bloodSugar ?? this.bloodSugar,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      temperature: temperature ?? this.temperature,
      notes: notes ?? this.notes,
    );
  }
}
