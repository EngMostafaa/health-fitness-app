// lib/models/medical_record_model.dart
class MedicalRecordModel {
  final String id;
  final String title;
  final String description;
  final String type;
  final DateTime date;
  final String? doctorName;
  final String? hospitalName;
  final List<String> attachments;
  final Map<String, dynamic>? details;
  final String? prescription;

  MedicalRecordModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.date,
    this.doctorName,
    this.hospitalName,
    this.attachments = const [],
    this.details,
    this.prescription,
  });

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      doctorName: json['doctor_name'],
      hospitalName: json['hospital_name'],
      attachments: List<String>.from(json['attachments'] ?? []),
      details: json['details'] is Map ? json['details'] : null,
      prescription: json['prescription'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type,
      'date': date.toIso8601String(),
      'doctor_name': doctorName,
      'hospital_name': hospitalName,
      'attachments': attachments,
      'details': details,
      'prescription': prescription,
    };
  }
}
