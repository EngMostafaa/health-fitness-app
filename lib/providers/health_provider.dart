// lib/providers/health_provider.dart
import 'package:flutter/material.dart';
import 'package:medical_app/models/appointment_model.dart';
import 'package:medical_app/models/physio_exercise_model.dart';
import 'package:medical_app/models/medical_record_model.dart';
import 'package:medical_app/models/symptom_model.dart';
import '../services/exercise_service.dart';
import '../services/medication_service.dart';
import '../services/appointment_service.dart';
import '../services/vitals_service.dart';
import '../services/physio_service.dart';
import '../services/medical_record_service.dart';
import '../services/symptom_service.dart';
import '../services/storage_service.dart';

class HealthProvider extends ChangeNotifier {
  final ExerciseService _exerciseService = ExerciseService();
  final MedicationService _medicationService = MedicationService();
  final AppointmentService _appointmentService = AppointmentService();
  final VitalsService _vitalsService = VitalsService();
  final PhysioService _physioService = PhysioService();
  final MedicalRecordService _medicalRecordService = MedicalRecordService();
  final SymptomService _symptomService = SymptomService();
  final StorageService _storageService = StorageService();

  bool _isLoading = false;
  String? _userRole;

  // Stats
  int _exercisesCount = 0;
  int _medicationsCount = 0;
  int _appointmentsCount = 0;
  int _totalCalories = 0;

  // Lists - Using Models
  List<Map<String, dynamic>> _recentExercises = [];
  List<AppointmentModel> _upcomingAppointments = [];
  List<Map<String, dynamic>> _todayMedications = [];

  // Vitals
  Map<String, dynamic>? _latestVitals;

  // Physio
  List<PhysioExerciseModel> _physioExercises = [];
  Map<String, dynamic>? _physioProgress;
  List<PhysioExerciseModel> _filteredPhysioExercises = [];

  // Medical Records
  List<MedicalRecordModel> _medicalRecords = [];
  List<MedicalRecordModel> _filteredMedicalRecords = [];
  List<String> _recordTypes = [];

  // Symptoms
  List<SymptomModel> _symptoms = [];
  List<SymptomModel> _filteredSymptoms = [];

  // ============ Getters ============
  bool get isLoading => _isLoading;
  String? get userRole => _userRole;
  int get exercisesCount => _exercisesCount;
  int get medicationsCount => _medicationsCount;
  int get appointmentsCount => _appointmentsCount;
  int get totalCalories => _totalCalories;
  List<Map<String, dynamic>> get recentExercises => _recentExercises;
  List<AppointmentModel> get upcomingAppointments => _upcomingAppointments;
  List<Map<String, dynamic>> get todayMedications => _todayMedications;
  Map<String, dynamic>? get latestVitals => _latestVitals;

  // Physio Getters
  List<PhysioExerciseModel> get physioExercises => _filteredPhysioExercises;
  List<PhysioExerciseModel> get allPhysioExercises => _physioExercises;
  Map<String, dynamic>? get physioProgress => _physioProgress;

  // Medical Records Getters
  List<MedicalRecordModel> get medicalRecords => _filteredMedicalRecords;
  List<MedicalRecordModel> get allMedicalRecords => _medicalRecords;
  List<String> get recordTypes => _recordTypes;

  // Symptoms Getters
  List<SymptomModel> get symptoms => _filteredSymptoms;
  List<SymptomModel> get allSymptoms => _symptoms;

  // ============ User Role Methods ============
  Future<void> loadUserRole() async {
    _userRole = _storageService.getUserRole();
    notifyListeners();
  }

  // ============ Dashboard Stats Methods ============
  Future<void> loadDashboardStats() async {
    _isLoading = true;
    notifyListeners();

    final exercisesResult = await _exerciseService.getExercises();
    if (exercisesResult['success']) {
      _exercisesCount = exercisesResult['total'] ?? 0;
      final exercises = exercisesResult['data'] as List? ?? [];
      _totalCalories = exercises.whereType<Map<String, dynamic>>().fold<int>(
            0,
            (sum, item) => sum + (item['calories_burned'] as int? ?? 0),
          );
    }

    final medicationsResult = await _medicationService.getMedications();
    if (medicationsResult['success']) {
      _medicationsCount = medicationsResult['total'] ?? 0;
    }

    final appointmentsResult = await _appointmentService.getAppointments();
    if (appointmentsResult['success']) {
      _appointmentsCount = appointmentsResult['total'] ?? 0;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRecentExercises() async {
    final result = await _exerciseService.getExercises(limit: 5);
    if (result['success'] && result['data'] != null) {
      _recentExercises = List<Map<String, dynamic>>.from(result['data']);
      notifyListeners();
    }
  }

  Future<void> loadUpcomingAppointments() async {
    final result = await _appointmentService.getUpcomingAppointments();
    if (result['success'] && result['data'] != null) {
      final List data = result['data'];
      _upcomingAppointments =
          data.map((json) => AppointmentModel.fromJson(json)).toList();
      notifyListeners();
    }
  }

  Future<void> loadTodayMedications() async {
    final result = await _medicationService.getTodayMedications();
    if (result['success'] && result['data'] != null) {
      _todayMedications = List<Map<String, dynamic>>.from(result['data']);
      notifyListeners();
    }
  }

  Future<void> loadLatestVitals() async {
    final result = await _vitalsService.getLatestVitals();
    if (result['success'] && result['data'] != null) {
      _latestVitals = result['data'];
      notifyListeners();
    }
  }

  // ============ Exercise CRUD Methods ============
  Future<bool> createExercise({
    required String name,
    required int reps,
    required int sets,
    required String difficulty,
    String? description,
    int? durationMinutes,
    int? caloriesBurned,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _exerciseService.createExercise(
      name: name,
      reps: reps,
      sets: sets,
      difficulty: difficulty,
      description: description,
      durationMinutes: durationMinutes,
      caloriesBurned: caloriesBurned,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadRecentExercises();
      return true;
    }
    return false;
  }

  Future<bool> updateExercise({
    required String id,
    String? name,
    String? description,
    int? reps,
    int? sets,
    String? difficulty,
    int? durationMinutes,
    int? caloriesBurned,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _exerciseService.updateExercise(
      id: id,
      name: name,
      reps: reps,
      sets: sets,
      difficulty: difficulty,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadRecentExercises();
      return true;
    }
    return false;
  }

  Future<bool> deleteExercise(String id) async {
    _isLoading = true;
    notifyListeners();

    final result = await _exerciseService.deleteExercise(id);

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadRecentExercises();
      return true;
    }
    return false;
  }

  // ============ Physio Methods ============
  Future<void> loadPhysioExercises({
    String? bodyPart,
    String? difficulty,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _physioService.getPhysioExercises(
      bodyPart: bodyPart,
      difficulty: difficulty,
    );

    if (result['success']) {
      _physioExercises = result['data'];
      _filteredPhysioExercises = _physioExercises;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPhysioProgress() async {
    final result = await _physioService.getPhysioProgress();
    if (result['success']) {
      _physioProgress = result['data'];
      notifyListeners();
    }
  }

  Future<bool> markPhysioExerciseCompleted(String id) async {
    final result = await _physioService.markExerciseCompleted(id);
    if (result['success']) {
      final index = _physioExercises.indexWhere((e) => e.id == id);
      if (index != -1) {
        final exercise = _physioExercises[index];
        _physioExercises[index] = PhysioExerciseModel(
          id: exercise.id,
          name: exercise.name,
          description: exercise.description,
          bodyPart: exercise.bodyPart,
          difficulty: exercise.difficulty,
          durationSeconds: exercise.durationSeconds,
          reps: exercise.reps,
          sets: exercise.sets,
          videoUrl: exercise.videoUrl,
          imageUrl: exercise.imageUrl,
          instructions: exercise.instructions,
          isCompleted: true,
        );
        _filteredPhysioExercises = _physioExercises;
        notifyListeners();
      }
      await loadPhysioProgress();
      return true;
    }
    return false;
  }

  void filterPhysioExercisesByBodyPart(String? bodyPart) {
    if (bodyPart == null || bodyPart.isEmpty) {
      _filteredPhysioExercises = _physioExercises;
    } else {
      _filteredPhysioExercises = _physioExercises
          .where((exercise) => exercise.bodyPart == bodyPart)
          .toList();
    }
    notifyListeners();
  }

  void filterPhysioExercisesByDifficulty(String? difficulty) {
    if (difficulty == null || difficulty.isEmpty) {
      _filteredPhysioExercises = _physioExercises;
    } else {
      _filteredPhysioExercises = _physioExercises
          .where((exercise) => exercise.difficulty == difficulty)
          .toList();
    }
    notifyListeners();
  }

  int getCompletedPhysioExercisesCount() {
    return _physioExercises.where((e) => e.isCompleted).length;
  }

  int getTotalPhysioExercisesCount() {
    return _physioExercises.length;
  }

  double getPhysioCompletionPercentage() {
    if (_physioExercises.isEmpty) return 0.0;
    return (getCompletedPhysioExercisesCount() / _physioExercises.length) * 100;
  }

  Future<void> loadAllPhysioData() async {
    await Future.wait([
      loadPhysioExercises(),
      loadPhysioProgress(),
    ]);
  }

  // ============ Medical Records Methods ============
  Future<void> loadMedicalRecords({String? type}) async {
    _isLoading = true;
    notifyListeners();

    final result = await _medicalRecordService.getMedicalRecords(type: type);

    if (result['success']) {
      _medicalRecords = result['data'];
      _filteredMedicalRecords = _medicalRecords;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRecordTypes() async {
    final result = await _medicalRecordService.getRecordTypes();
    if (result['success']) {
      _recordTypes = result['data'];
      notifyListeners();
    }
  }

  Future<bool> createMedicalRecord({
    required String title,
    required String description,
    required String type,
    required DateTime date,
    String? doctorName,
    String? hospitalName,
    String? prescription,
    Map<String, dynamic>? details,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _medicalRecordService.createMedicalRecord(
      title: title,
      description: description,
      type: type,
      date: date,
      doctorName: doctorName,
      hospitalName: hospitalName,
      prescription: prescription,
      details: details,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadMedicalRecords();
      return true;
    }
    return false;
  }

  Future<bool> updateMedicalRecord({
    required String id,
    String? title,
    String? description,
    String? doctorName,
    String? hospitalName,
    String? prescription,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _medicalRecordService.updateMedicalRecord(
      id: id,
      title: title,
      description: description,
      doctorName: doctorName,
      hospitalName: hospitalName,
      prescription: prescription,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadMedicalRecords();
      return true;
    }
    return false;
  }

  Future<bool> deleteMedicalRecord(String id) async {
    _isLoading = true;
    notifyListeners();

    final result = await _medicalRecordService.deleteMedicalRecord(id);

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadMedicalRecords();
      return true;
    }
    return false;
  }

  void filterMedicalRecordsByType(String? type) {
    if (type == null || type.isEmpty) {
      _filteredMedicalRecords = _medicalRecords;
    } else {
      _filteredMedicalRecords =
          _medicalRecords.where((record) => record.type == type).toList();
    }
    notifyListeners();
  }

  void filterMedicalRecordsByDateRange(DateTime start, DateTime end) {
    _filteredMedicalRecords = _medicalRecords
        .where(
            (record) => record.date.isAfter(start) && record.date.isBefore(end))
        .toList();
    notifyListeners();
  }

  Map<String, List<MedicalRecordModel>> getRecordsGroupedByType() {
    final Map<String, List<MedicalRecordModel>> grouped = {};
    for (final record in _medicalRecords) {
      if (!grouped.containsKey(record.type)) {
        grouped[record.type] = [];
      }
      grouped[record.type]!.add(record);
    }
    return grouped;
  }

  Future<void> loadAllMedicalRecordsData() async {
    await Future.wait([
      loadMedicalRecords(),
      loadRecordTypes(),
    ]);
  }

  // ============ Symptoms Methods ============
  Future<void> loadSymptoms({bool? isActive}) async {
    _isLoading = true;
    notifyListeners();

    final result = await _symptomService.getSymptoms(isActive: isActive);

    if (result['success']) {
      _symptoms = result['data'];
      _filteredSymptoms = _symptoms;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createSymptom({
    required String name,
    required String severity,
    DateTime? date,
    String? duration,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _symptomService.createSymptom(
      name: name,
      severity: severity,
      date: date,
      duration: duration,
      notes: notes,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadSymptoms();
      return true;
    }
    return false;
  }

  Future<bool> updateSymptom({
    required String id,
    String? name,
    String? severity,
    String? duration,
    String? notes,
    bool? isActive,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _symptomService.updateSymptom(
      id: id,
      name: name,
      severity: severity,
      duration: duration,
      notes: notes,
      isActive: isActive,
    );

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadSymptoms();
      return true;
    }
    return false;
  }

  Future<bool> deleteSymptom(String id) async {
    _isLoading = true;
    notifyListeners();

    final result = await _symptomService.deleteSymptom(id);

    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      await loadSymptoms();
      return true;
    }
    return false;
  }

  void filterSymptomsBySeverity(String? severity) {
    if (severity == null || severity.isEmpty || severity == 'الكل') {
      _filteredSymptoms = _symptoms;
    } else {
      String severityEn = _mapSeverityToEn(severity);
      _filteredSymptoms =
          _symptoms.where((s) => s.severity == severityEn).toList();
    }
    notifyListeners();
  }

  String _mapSeverityToEn(String severityAr) {
    switch (severityAr) {
      case 'خفيف':
        return 'mild';
      case 'متوسط':
        return 'medium';
      case 'شديد':
        return 'severe';
      default:
        return 'medium';
    }
  }

  String _mapSeverityToAr(String severityEn) {
    switch (severityEn) {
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

  // ============ Load All Data ============
  Future<void> loadAllDashboardData() async {
    _isLoading = true;
    notifyListeners();

    await loadUserRole();

    await Future.wait([
      loadDashboardStats(),
      loadRecentExercises(),
      loadUpcomingAppointments(),
      loadTodayMedications(),
      loadLatestVitals(),
      loadPhysioProgress(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  // ============ Clear Data ============
  void clearData() {
    _exercisesCount = 0;
    _medicationsCount = 0;
    _appointmentsCount = 0;
    _totalCalories = 0;
    _recentExercises = [];
    _upcomingAppointments = [];
    _todayMedications = [];
    _latestVitals = null;
    _userRole = null;

    // Physio
    _physioExercises = [];
    _filteredPhysioExercises = [];
    _physioProgress = null;

    // Medical Records
    _medicalRecords = [];
    _filteredMedicalRecords = [];
    _recordTypes = [];

    // Symptoms
    _symptoms = [];
    _filteredSymptoms = [];

    notifyListeners();
  }
}
