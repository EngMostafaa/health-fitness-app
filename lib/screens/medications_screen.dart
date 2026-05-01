// lib/screens/medications/medications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/health_provider.dart';
import '../../services/medication_service.dart';
import '../../models/medication_model.dart';
import '../../theme/app_theme.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  List<MedicationModel> _medications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    setState(() => _isLoading = true);
    final medicationService = MedicationService();
    final result = await medicationService.getMedications();
    if (result['success'] && result['data'] != null) {
      final List data = result['data'];
      setState(() {
        _medications =
            data.map((json) => MedicationModel.fromJson(json)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMedication(String id) async {
    final medicationService = MedicationService();
    final result = await medicationService.deleteMedication(id);
    if (result['success']) {
      await _loadMedications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم حذف الدواء')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'حدث خطأ')),
      );
    }
  }

  Future<void> _toggleMedicationStatus(MedicationModel med) async {
    final medicationService = MedicationService();
    final result = await medicationService.updateMedication(
      id: med.id,
      status: med.isActive ? 'inactive' : 'active',
    );
    if (result['success']) {
      await _loadMedications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'الأدوية',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded,
                color: AppTheme.primary, size: 28),
            onPressed: () => _showAddDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.grey),
            onPressed: _loadMedications,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _medications.isEmpty
              ? _buildEmpty()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _medications.length,
                  itemBuilder: (ctx, i) {
                    final med = _medications[i];
                    return _MedicationCard(
                      med: med,
                      onDelete: () => _deleteMedication(med.id),
                      onToggle: () => _toggleMedicationStatus(med),
                    );
                  },
                ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medication_rounded,
              size: 64, color: AppTheme.textLight.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            'لا توجد أدوية مسجلة',
            style: TextStyle(
                color: AppTheme.textMedium, fontSize: 16, fontFamily: 'Cairo'),
          ),
          const SizedBox(height: 8),
          const Text(
            'اضغط + لإضافة دواء جديد',
            style: TextStyle(
                color: AppTheme.textLight, fontSize: 13, fontFamily: 'Cairo'),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedFrequency = 'مرة يومياً';
    String selectedTime = '08:00';

    final List<String> frequencies = [
      'مرة يومياً',
      'مرتين يومياً',
      'ثلاث مرات يومياً',
      'كل أسبوع'
    ];

    final List<String> times = [
      '08:00',
      '09:00',
      '10:00',
      '11:00',
      '12:00',
      '13:00',
      '14:00',
      '15:00',
      '16:00',
      '17:00',
      '18:00',
      '19:00',
      '20:00'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setState2) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx2).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إضافة دواء جديد',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        fontFamily: 'Cairo'),
                  ),
                  const SizedBox(height: 20),

                  // اسم الدواء
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم الدواء *',
                      border: OutlineInputBorder(),
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 12),

                  // الجرعة
                  TextField(
                    controller: dosageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الجرعة (مثال: 500 مجم)',
                      border: OutlineInputBorder(),
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 12),

                  // التكرار
                  DropdownButtonFormField<String>(
                    value: selectedFrequency,
                    decoration: const InputDecoration(
                      labelText: 'التكرار',
                      border: OutlineInputBorder(),
                    ),
                    items: frequencies
                        .map((f) => DropdownMenuItem(
                            value: f,
                            child: Text(f,
                                style: const TextStyle(fontFamily: 'Cairo'))))
                        .toList(),
                    onChanged: (val) =>
                        setState2(() => selectedFrequency = val!),
                  ),
                  const SizedBox(height: 12),

                  // الوقت
                  DropdownButtonFormField<String>(
                    value: selectedTime,
                    decoration: const InputDecoration(
                      labelText: 'وقت الجرعة',
                      border: OutlineInputBorder(),
                    ),
                    items: times
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) => setState2(() => selectedTime = val!),
                  ),
                  const SizedBox(height: 12),

                  // ملاحظات
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 20),

                  // زر الحفظ
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameCtrl.text.isNotEmpty) {
                          final medicationService = MedicationService();

                          // حساب تاريخ الانتهاء (30 يوم من الآن)
                          final endDate =
                              DateTime.now().add(const Duration(days: 30));

                          final result =
                              await medicationService.createMedication(
                            name: nameCtrl.text,
                            dosage: dosageCtrl.text,
                            frequency: selectedFrequency,
                            time: selectedTime,
                            durationDays: 30,
                            instructions: notesCtrl.text.isNotEmpty
                                ? notesCtrl.text
                                : null,
                            endDate: endDate.toIso8601String(),
                          );

                          if (result['success']) {
                            await _loadMedications();
                            if (mounted) {
                              Navigator.pop(ctx2);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('✅ تم إضافة الدواء')),
                              );
                            }
                          } else if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text(result['message'] ?? 'حدث خطأ')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'حفظ الدواء',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ================= MEDICATION CARD WIDGET =================
class _MedicationCard extends StatelessWidget {
  final MedicationModel med;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _MedicationCard({
    required this.med,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = med.isActive;
    final textColor = isActive ? AppTheme.textDark : AppTheme.textLight;
    final iconColor = isActive ? AppTheme.primary : AppTheme.textLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Dismissible(
        key: Key(med.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child:
              const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
        ),
        onDismissed: (_) => onDelete(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color: iconColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor,
                        fontFamily: 'Cairo',
                        decoration:
                            isActive ? null : TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${med.dosage} • ${med.frequency}',
                      style: const TextStyle(
                          color: AppTheme.textMedium,
                          fontSize: 13,
                          fontFamily: 'Cairo'),
                    ),
                    if (med.instructions != null &&
                        med.instructions!.isNotEmpty)
                      Text(
                        med.instructions!,
                        style: const TextStyle(
                            color: AppTheme.textLight,
                            fontSize: 12,
                            fontFamily: 'Cairo'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '🕐 ${med.time}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.primary,
                                fontFamily: 'Cairo'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: isActive,
                onChanged: (_) => onToggle(),
                activeColor: AppTheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
