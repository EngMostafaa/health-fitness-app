// lib/screens/exercises/exercises_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/health_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/exercise_model.dart';
import '../../theme/app_theme.dart';
import '../../services/exercise_service.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String _selectedDifficulty = 'الكل';
  final List<String> _difficulties = ['الكل', 'سهل', 'متوسط', 'صعب'];
  List<ExerciseModel> _exercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final exerciseService = ExerciseService();
    final result = await exerciseService.getExercises();

    if (result['success'] && result['data'] != null) {
      final List data = result['data'];
      setState(() {
        _exercises = data.map((json) => ExerciseModel.fromJson(json)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  List<ExerciseModel> _getFilteredExercises() {
    if (_selectedDifficulty == 'الكل') {
      return _exercises;
    }
    String difficultyEn = _mapDifficultyToEn(_selectedDifficulty);
    return _exercises.where((e) => e.difficulty == difficultyEn).toList();
  }

  String _mapDifficultyToEn(String difficultyAr) {
    switch (difficultyAr) {
      case 'سهل':
        return 'easy';
      case 'متوسط':
        return 'medium';
      case 'صعب':
        return 'hard';
      default:
        return 'medium';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final filteredExercises = _getFilteredExercises();

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text(
              'التمارين',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadData,
              ),
            ],
          ),
          body: Column(
            children: [
              _buildDifficultyFilter(),
              Expanded(
                child: _buildExercisesList(filteredExercises),
              ),
            ],
          ),
          floatingActionButton: authProvider.userRole == 'admin' ||
                  authProvider.userRole == 'moderator'
              ? FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-exercise')
                        .then((_) => _loadData());
                  },
                  backgroundColor: AppTheme.primary,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'إضافة تمرين',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildDifficultyFilter() {
    return Container(
      color: Colors.white,
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: _difficulties.map((filter) {
          final selected = _selectedDifficulty == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedDifficulty = filter),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primary : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                filter,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExercisesList(List<ExerciseModel> exercises) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (exercises.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          return _buildExerciseCard(exercise);
        },
      ),
    );
  }

  Widget _buildExerciseCard(ExerciseModel exercise) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showExerciseDetails(context, exercise),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: exercise.difficultyColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: exercise.difficultyColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exercise.sets} مجموعات × ${exercise.reps} تكرارات',
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: exercise.difficultyColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            exercise.difficultyText,
                            style: TextStyle(
                              fontSize: 11,
                              color: exercise.difficultyColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (exercise.caloriesBurned != null)
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 2),
                              Text(
                                '${exercise.caloriesBurned} سعرة',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Icon(Icons.chevron_left, color: Colors.grey.shade400),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExerciseDetails(BuildContext context, ExerciseModel exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 50,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.fitness_center,
                          size: 40,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        exercise.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildDetailRow('عدد المجموعات', '${exercise.sets}'),
                    _buildDetailRow('عدد التكرارات', '${exercise.reps}'),
                    _buildDetailRow('الصعوبة', exercise.difficultyText),
                    if (exercise.durationMinutes != null)
                      _buildDetailRow(
                          'المدة', '${exercise.durationMinutes} دقيقة'),
                    if (exercise.caloriesBurned != null)
                      _buildDetailRow(
                          'السعرات', '${exercise.caloriesBurned} سعرة'),
                    if (exercise.description != null &&
                        exercise.description!.isNotEmpty)
                      _buildDetailRow('الوصف', exercise.description!),
                    const SizedBox(height: 20),
                    // Delete button for admin/moderator
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        if (authProvider.userRole == 'admin' ||
                            authProvider.userRole == 'moderator') {
                          return SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () =>
                                  _showDeleteConfirmation(context, exercise),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('حذف التمرين'),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, ExerciseModel exercise) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف التمرين'),
        content: Text('هل أنت متأكد من حذف "${exercise.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close bottom sheet

              final exerciseService = ExerciseService();
              final result = await exerciseService.deleteExercise(exercise.id);

              if (result['success']) {
                await _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ تم حذف التمرين')),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result['message'] ?? 'حدث خطأ')),
                  );
                }
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'لا توجد تمارين',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loadData,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
