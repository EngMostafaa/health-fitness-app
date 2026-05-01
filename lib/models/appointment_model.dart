// lib/models/appointment_model.dart
class AppointmentModel {
  final String id;
  final String doctorName;
  final String doctorSpecialty;
  final DateTime date;
  final String time;
  final String location;
  final String? status;
  final String? notes;
  final String? doctorPhone;

  AppointmentModel({
    required this.id,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.time,
    required this.location,
    this.status,
    this.notes,
    this.doctorPhone,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] ?? '',
      doctorName: json['doctor_name'] ?? '',
      doctorSpecialty: json['doctor_specialty'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      time: json['time'] ?? '',
      location: json['location'] ?? '',
      status: json['status'],
      notes: json['notes'],
      doctorPhone: json['doctor_phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_name': doctorName,
      'doctor_specialty': doctorSpecialty,
      'date': date.toIso8601String(),
      'time': time,
      'location': location,
      'status': status,
      'notes': notes,
      'doctor_phone': doctorPhone,
    };
  }
}
