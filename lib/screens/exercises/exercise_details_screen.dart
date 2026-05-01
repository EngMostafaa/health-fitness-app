// lib/screens/exercises/exercise_details_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../providers/health_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/exercise_service.dart';
import '../../theme/app_theme.dart';

class ExerciseDetailsScreen extends StatefulWidget {
  final ExerciseModel exercise;

  const ExerciseDetailsScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailsScreen> createState() => _ExerciseDetailsScreenState();
}

class _ExerciseDetailsScreenState extends State<ExerciseDetailsScreen> {
  late ExerciseModel _exercise;

  @override
  void initState() {
    super.initState();
    _exercise = widget.exercise;
  }

  String _mapDifficultyToAr(String difficultyEn) {
    switch (difficultyEn) {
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

  Color _getDifficultyColor(String difficulty) {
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

  @override
  Widget build(BuildContext context) {
    final difficultyColor = _getDifficultyColor(_exercise.difficulty);
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.userRole == 'admin' ||
        authProvider.userRole == 'moderator';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          _exercise.name,
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        elevation: 0,
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditDialog(context),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(context),
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: difficultyColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Icon(
                        Icons.fitness_center,
                        size: 60,
                        color: difficultyColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _exercise.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: difficultyColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _mapDifficultyToAr(_exercise.difficulty),
                        style: TextStyle(color: difficultyColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stats Card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'معلومات التمرين',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            'المجموعات',
                            '${_exercise.sets}',
                            Icons.view_module,
                            Colors.blue,
                          ),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'التكرارات',
                            '${_exercise.reps}',
                            Icons.repeat,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    if (_exercise.durationMinutes != null) ...[
                      const SizedBox(height: 12),
                      _buildStatItem(
                        'المدة',
                        '${_exercise.durationMinutes} دقيقة',
                        Icons.timer,
                        Colors.orange,
                      ),
                    ],
                    if (_exercise.caloriesBurned != null) ...[
                      const SizedBox(height: 12),
                      _buildStatItem(
                        'السعرات',
                        '${_exercise.caloriesBurned} سعرة',
                        Icons.local_fire_department,
                        Colors.red,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Description Card
            if (_exercise.description != null &&
                _exercise.description!.isNotEmpty)
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الوصف',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _exercise.description!,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final _nameController = TextEditingController(text: _exercise.name);
    final _descriptionController =
        TextEditingController(text: _exercise.description ?? '');
    final _repsController =
        TextEditingController(text: _exercise.reps.toString());
    final _setsController =
        TextEditingController(text: _exercise.sets.toString());
    final _durationController = TextEditingController(
        text: _exercise.durationMinutes?.toString() ?? '');
    final _caloriesController =
        TextEditingController(text: _exercise.caloriesBurned?.toString() ?? '');

    String _selectedDifficulty = _exercise.difficulty;

    final List<Map<String, String>> _difficulties = [
      {'value': 'easy', 'label': 'سهل'},
      {'value': 'medium', 'label': 'متوسط'},
      {'value': 'hard', 'label': 'صعب'},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: const Text('تعديل التمرين'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'اسم التمرين'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'الوصف'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _repsController,
                    decoration:
                        const InputDecoration(labelText: 'عدد التكرارات'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _setsController,
                    decoration:
                        const InputDecoration(labelText: 'عدد المجموعات'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedDifficulty,
                    decoration: const InputDecoration(labelText: 'الصعوبة'),
                    items: _difficulties.map((d) {
                      return DropdownMenuItem<String>(
                        value: d['value'],
                        child: Text(d['label']!),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedDifficulty = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _durationController,
                    decoration:
                        const InputDecoration(labelText: 'المدة (دقائق)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _caloriesController,
                    decoration: const InputDecoration(labelText: 'السعرات'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  // جمع البيانات
                  final name = _nameController.text;
                  final description = _descriptionController.text.isNotEmpty
                      ? _descriptionController.text
                      : null;
                  final reps = int.tryParse(_repsController.text);
                  final sets = int.tryParse(_setsController.text);
                  final durationMinutes =
                      int.tryParse(_durationController.text);
                  final caloriesBurned = int.tryParse(_caloriesController.text);

                  // تحديث التمرين
                  final exerciseService = ExerciseService();
                  final result = await exerciseService.updateExercise(
                    id: _exercise.id,
                    name: name,
                    reps: reps,
                    sets: sets,
                    difficulty: _selectedDifficulty,
                  );

                  if (result['success'] && mounted) {
                    // تحديث الكائن المحلي
                    setState(() {
                      _exercise = ExerciseModel(
                        id: _exercise.id,
                        name: name,
                        description: description,
                        reps: reps ?? _exercise.reps,
                        sets: sets ?? _exercise.sets,
                        durationMinutes: durationMinutes,
                        difficulty: _selectedDifficulty,
                        caloriesBurned: caloriesBurned,
                        createdAt: _exercise.createdAt,
                        updatedAt: DateTime.now(),
                      );
                    });

                    // تحديث في الـ Provider
                    final healthProvider =
                        Provider.of<HealthProvider>(context, listen: false);
                    await healthProvider.loadRecentExercises();

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✅ تم تحديث التمرين')),
                    );
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result['message'] ?? 'حدث خطأ')),
                    );
                  }
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف التمرين'),
        content: Text('هل أنت متأكد من حذف "${_exercise.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final exerciseService = ExerciseService();
              final result = await exerciseService.deleteExercise(_exercise.id);

              if (result['success'] && mounted) {
                // تحديث في الـ Provider
                final healthProvider =
                    Provider.of<HealthProvider>(context, listen: false);
                await healthProvider.loadRecentExercises();

                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to exercises list

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ تم حذف التمرين')),
                );
              } else if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result['message'] ?? 'حدث خطأ')),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
