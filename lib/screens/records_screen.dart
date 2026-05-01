// lib/screens/records/records_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../models/medical_record_model.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTypeFilter = 'الكل';

  final List<String> _typeFilters = ['الكل', 'زيارة', 'تحليل', 'أشعة', 'وصفة'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    await provider.loadAllMedicalRecordsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<HealthProvider, AuthProvider>(
      builder: (context, provider, authProvider, _) {
        // Filter records based on selected type
        final filteredRecords = _getFilteredRecords(provider);

        // Separate records by type for tabs
        final visits = filteredRecords.where((r) => r.type == 'زيارة').toList();
        final labResults = filteredRecords
            .where((r) => r.type == 'تحليل' || r.type == 'أشعة')
            .toList();

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text(
              'السجل الطبي',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.primary,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textLight,
              tabs: const [
                Tab(text: 'الزيارات'),
                Tab(text: 'التحاليل والأشعة'),
              ],
            ),
          ),
          body: Column(
            children: [
              // Type filter
              _buildTypeFilter(),
              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _VisitsTab(records: visits, provider: provider),
                    _LabResultsTab(records: labResults, provider: provider),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: authProvider.userRole == 'admin' ||
                  authProvider.userRole == 'moderator'
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddRecordDialog(context, provider),
                  backgroundColor: AppTheme.primary,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'إضافة سجل',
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

  Widget _buildTypeFilter() {
    return Container(
      color: Colors.white,
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: _typeFilters.map((filter) {
          final selected = _selectedTypeFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedTypeFilter = filter),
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

  List<MedicalRecordModel> _getFilteredRecords(HealthProvider provider) {
    if (_selectedTypeFilter == 'الكل') {
      return provider.allMedicalRecords;
    }
    return provider.allMedicalRecords
        .where((record) => record.type == _selectedTypeFilter)
        .toList();
  }

  void _showAddRecordDialog(BuildContext context, HealthProvider provider) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final doctorNameController = TextEditingController();
    final hospitalNameController = TextEditingController();
    final prescriptionController = TextEditingController();

    String selectedType = 'زيارة';
    DateTime selectedDate = DateTime.now();

    final List<String> recordTypes = ['زيارة', 'تحليل', 'أشعة', 'وصفة'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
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
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          'إضافة سجل طبي',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'العنوان',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v?.isEmpty == true ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 12),

                      // Type
                      DropdownButtonFormField<String>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'النوع',
                          border: OutlineInputBorder(),
                        ),
                        items: recordTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => selectedType = v!),
                      ),
                      const SizedBox(height: 12),

                      // Date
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
                                _formatDate(selectedDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.calendar_today,
                                  color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Description
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'الوصف',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),

                      // Doctor Name (for visits)
                      if (selectedType == 'زيارة')
                        TextFormField(
                          controller: doctorNameController,
                          decoration: const InputDecoration(
                            labelText: 'اسم الطبيب',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 12),

                      // Hospital Name (for visits)
                      if (selectedType == 'زيارة')
                        TextFormField(
                          controller: hospitalNameController,
                          decoration: const InputDecoration(
                            labelText: 'اسم المستشفى',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 12),

                      // Prescription (for visits)
                      if (selectedType == 'زيارة')
                        TextFormField(
                          controller: prescriptionController,
                          decoration: const InputDecoration(
                            labelText: 'الوصفة',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final success =
                                  await provider.createMedicalRecord(
                                title: titleController.text,
                                description: descriptionController.text,
                                type: selectedType,
                                date: selectedDate,
                                doctorName: doctorNameController.text.isNotEmpty
                                    ? doctorNameController.text
                                    : null,
                                hospitalName:
                                    hospitalNameController.text.isNotEmpty
                                        ? hospitalNameController.text
                                        : null,
                                prescription:
                                    prescriptionController.text.isNotEmpty
                                        ? prescriptionController.text
                                        : null,
                              );

                              if (success && context.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('✅ تم إضافة السجل بنجاح'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'حفظ',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// ================= VISITS TAB =================
class _VisitsTab extends StatelessWidget {
  final List<MedicalRecordModel> records;
  final HealthProvider provider;

  const _VisitsTab({
    required this.records,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (records.isEmpty) {
      return _buildEmpty(
        'لا توجد زيارات مسجلة',
        Icons.medical_information_rounded,
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadMedicalRecords(type: 'زيارة'),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        itemBuilder: (context, index) {
          final record = records[index];
          return _buildRecordCard(record, context, provider);
        },
      ),
    );
  }

  Widget _buildRecordCard(MedicalRecordModel record, BuildContext context,
      HealthProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showRecordDetails(context, record),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getTypeColor(record.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getTypeIcon(record.type),
                      color: _getTypeColor(record.type),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          record.type,
                          style: TextStyle(
                            color: _getTypeColor(record.type),
                            fontSize: 12,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatDate(record.date),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 20, color: Colors.red),
                        onPressed: () => _showDeleteConfirmation(
                            context, record.id, provider),
                      ),
                    ],
                  ),
                ],
              ),
              if (record.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  record.description,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (record.doctorName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'د. ${record.doctorName}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showRecordDetails(BuildContext context, MedicalRecordModel record) {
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
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getTypeColor(record.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          _getTypeIcon(record.type),
                          size: 40,
                          color: _getTypeColor(record.type),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        record.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getTypeColor(record.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          record.type,
                          style: TextStyle(color: _getTypeColor(record.type)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildDetailRow('التاريخ', _formatDate(record.date)),
                    if (record.doctorName != null)
                      _buildDetailRow('الطبيب', 'د. ${record.doctorName}'),
                    if (record.hospitalName != null)
                      _buildDetailRow('المستشفى', record.hospitalName!),
                    if (record.description.isNotEmpty)
                      _buildDetailRow('الوصف', record.description),
                    if (record.prescription != null) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      const Text(
                        'الوصفة',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(record.prescription!),
                    ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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

  void _showDeleteConfirmation(
      BuildContext context, String id, HealthProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السجل'),
        content: const Text('هل أنت متأكد من حذف هذا السجل؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteMedicalRecord(id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ تم حذف السجل بنجاح'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'زيارة':
        return Icons.medical_information;
      case 'تحليل':
        return Icons.science;
      case 'أشعة':
        return Icons.image;
      case 'وصفة':
        return Icons.assignment;
      default:
        return Icons.folder;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'زيارة':
        return Colors.blue;
      case 'تحليل':
        return Colors.green;
      case 'أشعة':
        return Colors.orange;
      case 'وصفة':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

// ================= LAB RESULTS TAB =================
class _LabResultsTab extends StatelessWidget {
  final List<MedicalRecordModel> records;
  final HealthProvider provider;

  const _LabResultsTab({
    required this.records,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (records.isEmpty) {
      return _buildEmpty(
        'لا توجد تحاليل أو أشعة مسجلة',
        Icons.science_rounded,
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadMedicalRecords(type: 'تحليل'),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        itemBuilder: (context, index) {
          final record = records[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: InkWell(
              onTap: () => _showRecordDetails(context, record),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getTypeColor(record.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getTypeIcon(record.type),
                        color: _getTypeColor(record.type),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            record.type,
                            style: TextStyle(
                              color: _getTypeColor(record.type),
                              fontSize: 12,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          if (record.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              record.description,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatDate(record.date),
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        IconButton(
                          icon: const Icon(Icons.delete,
                              size: 20, color: Colors.red),
                          onPressed: () => _showDeleteConfirmation(
                              context, record.id, provider),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRecordDetails(BuildContext context, MedicalRecordModel record) {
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
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getTypeColor(record.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          _getTypeIcon(record.type),
                          size: 40,
                          color: _getTypeColor(record.type),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        record.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getTypeColor(record.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          record.type,
                          style: TextStyle(color: _getTypeColor(record.type)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildDetailRow('التاريخ', _formatDate(record.date)),
                    if (record.doctorName != null)
                      _buildDetailRow('الطبيب', 'د. ${record.doctorName}'),
                    if (record.hospitalName != null)
                      _buildDetailRow('المستشفى', record.hospitalName!),
                    if (record.description.isNotEmpty)
                      _buildDetailRow('الوصف', record.description),
                    if (record.prescription != null) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      const Text(
                        'النتائج',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(record.prescription!),
                    ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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

  void _showDeleteConfirmation(
      BuildContext context, String id, HealthProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السجل'),
        content: const Text('هل أنت متأكد من حذف هذا السجل؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteMedicalRecord(id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ تم حذف السجل بنجاح'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'زيارة':
        return Icons.medical_information;
      case 'تحليل':
        return Icons.science;
      case 'أشعة':
        return Icons.image;
      case 'وصفة':
        return Icons.assignment;
      default:
        return Icons.folder;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'زيارة':
        return Colors.blue;
      case 'تحليل':
        return Colors.green;
      case 'أشعة':
        return Colors.orange;
      case 'وصفة':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

// ================= HELPER WIDGET =================
Widget _buildEmpty(String msg, IconData icon) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 64, color: AppTheme.textLight.withOpacity(0.4)),
        const SizedBox(height: 16),
        Text(
          msg,
          style: const TextStyle(
            color: AppTheme.textMedium,
            fontSize: 16,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    ),
  );
}
