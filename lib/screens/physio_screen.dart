// lib/screens/physio/physio_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../providers/auth_provider.dart'; // أضف هذا import
import '../models/physio_exercise_model.dart';
import '../theme/app_theme.dart';

class PhysioScreen extends StatefulWidget {
  const PhysioScreen({super.key});

  @override
  State<PhysioScreen> createState() => _PhysioScreenState();
}

class _PhysioScreenState extends State<PhysioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _selectedBodyPart = 'الكل';
  String _selectedDifficulty = 'الكل';

  final List<String> _bodyParts = ['الكل', 'رقبة', 'كتف', 'ظهر', 'ركبة', 'قدم'];
  final List<String> _difficulties = ['الكل', 'سهل', 'متوسط', 'صعب'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    await provider.loadAllPhysioData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // استخدم Consumer2 لمراقبة كلا الـ Providers
    return Consumer2<HealthProvider, AuthProvider>(
      builder: (context, healthProvider, authProvider, _) {
        final exercises = _getFilteredExercises(healthProvider);

        final totalExercises = healthProvider.allPhysioExercises.length;
        final completedCount =
            healthProvider.getCompletedPhysioExercisesCount();
        final completionPercentage =
            healthProvider.getPhysioCompletionPercentage();

        return Scaffold(
          backgroundColor: AppTheme.background,

          body: Column(
            children: [
              // ================= HEADER =================
              _buildHeader(
                  completedCount, totalExercises, completionPercentage),

              // ================= FILTERS =================
              _buildFilters(),

              // ================= TABS =================
              Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppTheme.primary,
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.textLight,
                  tabs: const [
                    Tab(text: 'التمارين'),
                    Tab(text: 'تقدمي'),
                  ],
                ),
              ),

              // ================= CONTENT =================
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExercisesTab(exercises, healthProvider),
                    _buildProgressTab(healthProvider),
                  ],
                ),
              ),
            ],
          ),

          // ================= FLOATING ACTION BUTTON =================
          // استخدام authProvider للتحقق من الصلاحيات
          floatingActionButton: authProvider.userRole == 'admin' ||
                  authProvider.userRole == 'moderator'
              ? FloatingActionButton.extended(
                  onPressed: () =>
                      _showAddExerciseDialog(context, healthProvider),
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

  // ================= FILTER LOGIC =================
  List<PhysioExerciseModel> _getFilteredExercises(HealthProvider provider) {
    List<PhysioExerciseModel> filtered = provider.allPhysioExercises;

    if (_selectedBodyPart != 'الكل') {
      filtered =
          filtered.where((e) => e.bodyPart == _selectedBodyPart).toList();
    }

    if (_selectedDifficulty != 'الكل') {
      String difficultyEn = _mapDifficultyToEn(_selectedDifficulty);
      filtered = filtered.where((e) => e.difficulty == difficultyEn).toList();
    }

    return filtered;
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

  // ================= HEADER =================
  Widget _buildHeader(
      int completedCount, int totalExercises, double percentage) {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D4A3A), AppTheme.primaryLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'العلاج الطبيعي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تمارين مكتملة: $completedCount من $totalExercises',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
              _buildProgressRing(percentage),
            ],
          ),
        ),
      ),
    );
  }

  // ================= PROGRESS RING =================
  Widget _buildProgressRing(double percentage) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 70,
          height: 70,
          child: CircularProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            strokeWidth: 5,
          ),
        ),
        Text(
          '${percentage.toInt()}%',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }

  // ================= FILTERS =================
  Widget _buildFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          // Body parts filter
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: _bodyParts.map((filter) {
                final selected = _selectedBodyPart == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBodyPart = filter),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.primary : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontFamily: 'Cairo',
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Difficulty filter
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: _difficulties.map((filter) {
                final selected = _selectedDifficulty == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDifficulty = filter),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.primary : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontFamily: 'Cairo',
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ================= EXERCISES TAB =================
  Widget _buildExercisesTab(
      List<PhysioExerciseModel> exercises, HealthProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'لا توجد تمارين',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _buildExerciseCard(exercise, provider);
      },
    );
  }

  // ================= EXERCISE CARD =================
  Widget _buildExerciseCard(
      PhysioExerciseModel exercise, HealthProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _showExerciseDetails(context, exercise, provider),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Checkbox(
                value: exercise.isCompleted,
                onChanged: (value) async {
                  if (value == true && !exercise.isCompleted) {
                    await provider.markPhysioExerciseCompleted(exercise.id);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ تم إكمال التمرين!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                activeColor: AppTheme.primary,
              ),
              const SizedBox(width: 12),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getBodyPartIcon(exercise.bodyPart),
                  size: 30,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exercise.sets} مجموعات × ${exercise.reps} تكرارات',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getDifficultyColor(exercise.difficulty)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _mapDifficultyToAr(exercise.difficulty),
                            style: TextStyle(
                              fontSize: 11,
                              color: _getDifficultyColor(exercise.difficulty),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            exercise.bodyPart,
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  const Icon(Icons.timer, size: 20, color: Colors.grey),
                  const SizedBox(height: 4),
                  Text(
                    _formatDuration(exercise.durationSeconds),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= EXERCISE DETAILS DIALOG =================
  void _showExerciseDetails(BuildContext context, PhysioExerciseModel exercise,
      HealthProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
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
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          _getBodyPartIcon(exercise.bodyPart),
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
                    const SizedBox(height: 8),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getDifficultyColor(exercise.difficulty)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _mapDifficultyToAr(exercise.difficulty),
                              style: TextStyle(
                                  color:
                                      _getDifficultyColor(exercise.difficulty)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(exercise.bodyPart),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildDetailRow('المجموعات', exercise.sets.toString()),
                    _buildDetailRow('التكرارات', exercise.reps.toString()),
                    _buildDetailRow(
                        'المدة', _formatDuration(exercise.durationSeconds)),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'التعليمات',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...exercise.instructions.map(
                      (instruction) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontSize: 16)),
                            Expanded(child: Text(instruction)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: exercise.isCompleted
                            ? null
                            : () async {
                                await provider
                                    .markPhysioExerciseCompleted(exercise.id);
                                Navigator.pop(context);
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('✅ تم إكمال التمرين!')),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          exercise.isCompleted
                              ? '✓ تم الإكمال'
                              : 'تأكيد الإكمال',
                          style: const TextStyle(
                              fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ================= PROGRESS TAB =================
  Widget _buildProgressTab(HealthProvider provider) {
    final completedCount = provider.getCompletedPhysioExercisesCount();
    final totalExercises = provider.allPhysioExercises.length;
    final percentage = provider.getPhysioCompletionPercentage();

    final Map<String, List<PhysioExerciseModel>> groupedByBodyPart = {};
    for (final exercise in provider.allPhysioExercises) {
      if (!groupedByBodyPart.containsKey(exercise.bodyPart)) {
        groupedByBodyPart[exercise.bodyPart] = [];
      }
      groupedByBodyPart[exercise.bodyPart]!.add(exercise);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'التقدم العام',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 120,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primary),
                            strokeWidth: 8,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${percentage.toInt()}%',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            ),
                            Text(
                              'مكتمل',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('كل التمارين', totalExercises.toString()),
                      _buildStatItem('مكتملة', completedCount.toString()),
                      _buildStatItem('متبقي',
                          (totalExercises - completedCount).toString()),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'التقدم حسب المنطقة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...groupedByBodyPart.entries.map((entry) {
            final total = entry.value.length;
            final completed = entry.value.where((e) => e.isCompleted).length;
            final progress = total == 0 ? 0.0 : completed / total;
            return _buildBodyPartProgress(
                entry.key, completed, total, progress);
          }),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildBodyPartProgress(
      String bodyPart, int completed, int total, double progress) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_getBodyPartIcon(bodyPart),
                    size: 24, color: AppTheme.primary),
                const SizedBox(width: 12),
                Text(
                  bodyPart,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text('$completed / $total',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ADD EXERCISE DIALOG =================
  void _showAddExerciseDialog(BuildContext context, HealthProvider provider) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedBodyPart = 'ظهر';
    String selectedDifficulty = 'medium';
    final repsController = TextEditingController();
    final setsController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة تمرين جديد'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'اسم التمرين'),
                    validator: (v) => v?.isEmpty == true ? 'مطلوب' : null,
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'الوصف'),
                    maxLines: 2,
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedBodyPart,
                    decoration: const InputDecoration(labelText: 'المنطقة'),
                    items: ['رقبة', 'كتف', 'ظهر', 'ركبة', 'قدم']
                        .map((part) =>
                            DropdownMenuItem(value: part, child: Text(part)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedBodyPart = v!),
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedDifficulty,
                    decoration: const InputDecoration(labelText: 'الصعوبة'),
                    items: const [
                      DropdownMenuItem(value: 'easy', child: Text('سهل')),
                      DropdownMenuItem(value: 'medium', child: Text('متوسط')),
                      DropdownMenuItem(value: 'hard', child: Text('صعب')),
                    ],
                    onChanged: (v) => setState(() => selectedDifficulty = v!),
                  ),
                  TextFormField(
                    controller: repsController,
                    decoration:
                        const InputDecoration(labelText: 'عدد التكرارات'),
                    keyboardType: TextInputType.number,
                  ),
                  TextFormField(
                    controller: setsController,
                    decoration:
                        const InputDecoration(labelText: 'عدد المجموعات'),
                    keyboardType: TextInputType.number,
                  ),
                  TextFormField(
                    controller: durationController,
                    decoration:
                        const InputDecoration(labelText: 'المدة (ثانية)'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  // TODO: Implement create exercise API
                  Navigator.pop(context);
                }
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  // ================= HELPER FUNCTIONS =================
  IconData _getBodyPartIcon(String bodyPart) {
    switch (bodyPart) {
      case 'رقبة':
        return Icons.accessibility_new;
      case 'كتف':
        return Icons.accessibility;
      case 'ظهر':
        return Icons.airline_seat_recline_normal;
      case 'ركبة':
        return Icons.health_and_safety;
      case 'قدم':
        return Icons.directions_walk;
      default:
        return Icons.fitness_center;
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

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0) {
      return '$minutes دقيقة';
    }
    return '$remainingSeconds ثانية';
  }
}
