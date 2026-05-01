class Symptom {
  final String id;
  final String name;
  final int severity;
  final DateTime date;
  final String notes;
  final String bodyPart;

  Symptom({
    required this.id,
    required this.name,
    required this.severity,
    required this.date,
    this.notes = '',
    this.bodyPart = '',
  });
}

class Appointment {
  final String id;
  final String title;
  final String doctorName;
  final String specialty;
  final DateTime dateTime;
  final String location;
  final String notes;
  bool isCompleted;

  Appointment({
    required this.id,
    required this.title,
    required this.doctorName,
    required this.specialty,
    required this.dateTime,
    required this.location,
    required this.notes,
    this.isCompleted = false,
  });
}

class VitalSigns {
  final String id;
  final DateTime date;

  final double? bloodPressureSystolic;
  final double? bloodPressureDiastolic;
  final double? heartRate;
  final double? bloodSugar;
  final double? weight;

  VitalSigns({
    required this.id,
    required this.date,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.bloodSugar,
    this.weight,
  });
}

class PhysioExercise {
  final String id;
  final String name;
  final String description;

  final String bodyPart;
  final String category;
  final String difficulty;

  final int sets;
  final int repsOrSeconds;
  final bool isTimed;

  final String therapistName;
  final DateTime createdAt;

  final List<ExerciseLog> logs;

  PhysioExercise({
    required this.id,
    required this.name,
    required this.description,
    required this.bodyPart,
    required this.category,
    required this.sets,
    required this.repsOrSeconds,
    required this.isTimed,
    required this.difficulty,
    required this.therapistName,
    required this.createdAt,
    required this.logs,
  });
}

class ExerciseLog {
  final String id;
  final DateTime date;
  final int completedSets;
  final int painLevel;

  ExerciseLog({
    required this.id,
    required this.date,
    required this.completedSets,
    required this.painLevel,
  });
}

class Medication {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final List<String> times;
  final String notes;
  final DateTime startDate;
  bool isFinished;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.notes,
    required this.startDate,
    this.isFinished = false,
  });
}

class MedicalRecord {
  final String id;
  final String title;
  final String type; // lab, xray, prescription, other

  final DateTime date;
  final String doctorName;
  final String notes;

  final List<String> tags;

  MedicalRecord({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    this.doctorName = '',
    this.notes = '',
    this.tags = const [],
  });
}

class MedicalVisit {
  final String id;
  final String doctorName;
  final String specialty;
  final DateTime date;
  final String location;
  final String diagnosis;
  final String treatment;
  final String notes;
  final List<String> prescriptions;
  bool isCompleted;

  MedicalVisit({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.location,
    required this.diagnosis,
    required this.treatment,
    required this.notes,
    this.prescriptions = const [],
    this.isCompleted = false,
  });
}
