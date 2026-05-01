// lib/screens/vitals/vitals_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/health_provider.dart';
import '../../services/vitals_service.dart';
import '../../models/vital_signs_model.dart';
import '../../theme/app_theme.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  int _selectedTab = 0;
  bool _isLoading = false;
  List<VitalSignsModel> _vitalsHistory = [];

  final List<String> _tabs = ['الضغط', 'السكر', 'الوزن', 'القلب'];

  @override
  void initState() {
    super.initState();
    _loadVitalsHistory();
  }

  Future<void> _loadVitalsHistory() async {
    setState(() => _isLoading = true);
    final vitalsService = VitalsService();
    final result = await vitalsService.getVitalsHistory();
    if (result['success'] && result['data'] != null) {
      final List data = result['data'];
      setState(() {
        _vitalsHistory =
            data.map((json) => VitalSignsModel.fromJson(json)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  // ================= DELETE VITAL SIGN =================
  Future<void> _deleteVital(String id) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف القياس'),
        content: const Text('هل أنت متأكد من حذف هذا القياس؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    final vitalsService = VitalsService();
    final result = await vitalsService.deleteVitalSigns(id);

    setState(() => _isLoading = false);

    if (result['success']) {
      await _loadVitalsHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم حذف القياس'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'حدث خطأ'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'القياسات الصحية',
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
            onPressed: _loadVitalsHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildCurrentValues(),
                        const SizedBox(height: 20),
                        _buildSimpleChart(),
                        const SizedBox(height: 20),
                        _buildHistory(),
                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ================= TAB BAR =================
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final selected = i == _selectedTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.primary : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : AppTheme.textMedium,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ================= CURRENT VALUES =================
  Widget _buildCurrentValues() {
    final latestVital = _vitalsHistory.isNotEmpty ? _vitalsHistory.first : null;

    if (latestVital == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'لا توجد بيانات بعد\nاضغط على + لإضافة قياسات',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
    }

    String value = '';
    String unit = '';
    String label = '';
    Color color = AppTheme.primary;
    String status = '';

    switch (_selectedTab) {
      case 0: // Blood Pressure
        value =
            '${latestVital.bloodPressureSystolic?.toInt() ?? 0}/${latestVital.bloodPressureDiastolic?.toInt() ?? 0}';
        unit = 'mmHg';
        label = 'ضغط الدم';
        color = Colors.red;
        final s = latestVital.bloodPressureSystolic ?? 0;
        status = s < 120
            ? 'ممتاز'
            : s < 130
                ? 'طبيعي'
                : s < 140
                    ? 'مرتفع قليلاً'
                    : 'مرتفع';
        break;

      case 1: // Blood Sugar
        value = '${latestVital.bloodSugar?.toInt() ?? 0}';
        unit = 'mg/dL';
        label = 'سكر الدم';
        color = Colors.orange;
        final sg = latestVital.bloodSugar ?? 0;
        status = sg < 100
            ? 'ممتاز'
            : sg < 126
                ? 'طبيعي'
                : 'مرتفع';
        break;

      case 2: // Weight
        value = '${latestVital.weight ?? 0}';
        unit = 'كجم';
        label = 'الوزن';
        color = AppTheme.primary;
        status = 'مسجل';
        break;

      case 3: // Heart Rate
        value = '${latestVital.heartRate?.toInt() ?? 0}';
        unit = 'نبضة/دقيقة';
        label = 'القلب';
        color = Colors.purple;
        final hr = latestVital.heartRate ?? 0;
        status = hr >= 60 && hr <= 100 ? 'طبيعي' : 'غير طبيعي';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontFamily: 'Cairo')),
              const SizedBox(height: 6),
              Text(
                '$value $unit',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(status, style: TextStyle(color: color)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getDateText(latestVital.date),
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }

  // ================= GET DATA =================
  List<double> _getData() {
    if (_vitalsHistory.isEmpty) return [];

    switch (_selectedTab) {
      case 0: // Blood Pressure - use systolic
        return _vitalsHistory
            .map((e) => e.bloodPressureSystolic?.toDouble() ?? 0)
            .toList();
      case 1: // Blood Sugar
        return _vitalsHistory
            .map((e) => e.bloodSugar?.toDouble() ?? 0)
            .toList();
      case 2: // Weight
        return _vitalsHistory.map((e) => e.weight?.toDouble() ?? 0).toList();
      case 3: // Heart Rate
        return _vitalsHistory.map((e) => e.heartRate?.toDouble() ?? 0).toList();
      default:
        return [];
    }
  }

  // ================= SIMPLE CHART =================
  Widget _buildSimpleChart() {
    final data = _getData();
    if (data.length < 2) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'أضف قياسات إضافية لعرض الرسم البياني',
            style: TextStyle(fontFamily: 'Cairo', color: Colors.grey),
          ),
        ),
      );
    }

    final max = data.reduce((a, b) => a > b ? a : b);
    final min = data.reduce((a, b) => a < b ? a : b);
    final range = (max - min == 0) ? 1 : (max - min);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الرسم البياني',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children:
                  List.generate(data.length > 10 ? 10 : data.length, (index) {
                final v = data[index];
                final height = ((v - min) / range * 100).clamp(10, 120);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_vitalsHistory[index].date.day}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ================= HISTORY =================
  Widget _buildHistory() {
    if (_vitalsHistory.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'لا توجد قياسات سابقة',
            style: TextStyle(fontFamily: 'Cairo', color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'القياسات السابقة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _vitalsHistory.length > 10 ? 10 : _vitalsHistory.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final vital = _vitalsHistory[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primary.withOpacity(0.1),
                  child: Text(
                    '${vital.date.day}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                title: Text(_getValueText(vital)),
                subtitle: Text(_getDateText(vital.date)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_getUnitText()),
                    const SizedBox(width: 8),
                    IconButton(
                      icon:
                          const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _deleteVital(vital.id),
                      tooltip: 'حذف',
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ================= ADD DIALOG =================
  void _showAddDialog(BuildContext context) {
    final bpSController = TextEditingController();
    final bpDController = TextEditingController();
    final hrController = TextEditingController();
    final sugarController = TextEditingController();
    final weightController = TextEditingController();
    final heightController = TextEditingController();
    final temperatureController = TextEditingController();
    final notesController = TextEditingController();

    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'إضافة قياس جديد',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),

                    // Date picker
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: ctx,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => selectedDate = date);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                            const Icon(Icons.calendar_today,
                                color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Heart Rate
                    TextField(
                      controller: hrController,
                      decoration: const InputDecoration(
                        labelText: 'معدل ضربات القلب (bpm)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Blood Pressure Systolic
                    TextField(
                      controller: bpSController,
                      decoration: const InputDecoration(
                        labelText: 'الضغط الانقباضي (mmHg)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Blood Pressure Diastolic
                    TextField(
                      controller: bpDController,
                      decoration: const InputDecoration(
                        labelText: 'الضغط الانبساطي (mmHg)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Blood Sugar
                    TextField(
                      controller: sugarController,
                      decoration: const InputDecoration(
                        labelText: 'سكر الدم (mg/dL)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Weight
                    TextField(
                      controller: weightController,
                      decoration: const InputDecoration(
                        labelText: 'الوزن (kg)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Height
                    TextField(
                      controller: heightController,
                      decoration: const InputDecoration(
                        labelText: 'الطول (cm) - اختياري',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Temperature
                    TextField(
                      controller: temperatureController,
                      decoration: const InputDecoration(
                        labelText: 'درجة الحرارة (°C) - اختياري',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Notes
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظات (اختياري)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    ElevatedButton(
                      onPressed: () async {
                        print('🟢🟢🟢 BUTTON PRESSED! 🟢🟢🟢');

                        final heartRate = int.tryParse(hrController.text);
                        if (heartRate == null || heartRate == 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                                content: Text('❌ معدل ضربات القلب مطلوب')),
                          );
                          return;
                        }

                        print('🟢 Heart Rate: $heartRate');
                        print(
                            '🟢 BP: ${bpSController.text}/${bpDController.text}');
                        print('🟢 Weight: ${weightController.text}');

                        final vitalsService = VitalsService();
                        final result = await vitalsService.createVitalSigns(
                          heartRate: heartRate,
                          systolicBp: int.tryParse(bpSController.text),
                          diastolicBp: int.tryParse(bpDController.text),
                          bloodSugar: double.tryParse(sugarController.text),
                          weight: double.tryParse(weightController.text),
                          height: double.tryParse(heightController.text),
                          temperature:
                              double.tryParse(temperatureController.text),
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );

                        print('🟢 Result success: ${result['success']}');
                        print('🟢 Result message: ${result['message']}');

                        if (result['success']) {
                          await _loadVitalsHistory();

                          if (mounted) {
                            Navigator.pop(ctx);
                          }

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ تم إضافة القياس'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } else if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(result['message'] ?? 'حدث خطأ'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      child: const Text('حفظ',
                          style: TextStyle(color: Colors.white)),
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

  // ================= HELPER METHODS =================
  String _getValueText(VitalSignsModel vital) {
    switch (_selectedTab) {
      case 0:
        return '${vital.bloodPressureSystolic ?? 0}/${vital.bloodPressureDiastolic ?? 0} mmHg';
      case 1:
        return '${vital.bloodSugar ?? 0} mg/dL';
      case 2:
        return '${vital.weight ?? 0} kg';
      case 3:
        return '${vital.heartRate ?? 0} bpm';
      default:
        return '';
    }
  }

  String _getUnitText() {
    switch (_selectedTab) {
      case 0:
        return 'mmHg';
      case 1:
        return 'mg/dL';
      case 2:
        return 'kg';
      case 3:
        return 'bpm';
      default:
        return '';
    }
  }

  String _getDateText(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
