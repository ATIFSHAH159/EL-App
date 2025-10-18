import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Theme/App_colors.dart';
import '../Services/medicine_service.dart';
import '../Services/notification_service.dart';

class Medicine extends StatefulWidget {
  const Medicine({super.key});

  @override
  State<Medicine> createState() => _MedicineState();
}

class _MedicineState extends State<Medicine> {
  final TextEditingController _searchController = TextEditingController();
  final MedicineService _medicineService = MedicineService();
  final NotificationService _notificationService = NotificationService();
  List<MedicineData> medicines = [];
  List<MedicineData> filteredMedicines = [];

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _searchController.addListener(_filterMedicines);
  }

  Future<void> _initializeServices() async {
    await _medicineService.init();
    await _notificationService.init();
    await _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    final loadedMedicines = await _medicineService.getAllMedicines();
    setState(() {
      medicines = loadedMedicines;
      _filterMedicines();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterMedicines() {
    setState(() {
      if (_searchController.text.isEmpty) {
        filteredMedicines = medicines;
      } else {
        filteredMedicines = medicines
            .where(
              (medicine) => medicine.name.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              ),
            )
            .toList();
      }
    });
  }

  void _showAddMedicineModal({MedicineData? medicineToEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddMedicineModal(
        medicineService: _medicineService,
        notificationService: _notificationService,
        medicineToEdit: medicineToEdit,
        onSave: (medicineData) async {
          if (medicineToEdit != null) {
            // Update existing medicine
            await _medicineService.updateMedicine(medicineData);
          } else {
            // Add new medicine
            await _medicineService.addMedicine(medicineData);
          }
          // Schedule notifications
          await _notificationService.scheduleMedicineReminders(medicineData);
          await _loadMedicines();
        },
      ),
    );
  }

  Future<void> _deleteMedicine(MedicineData medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: Text('Are you sure you want to delete ${medicine.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _medicineService.deleteMedicine(medicine.id);
      await _notificationService.cancelMedicineReminders(medicine.id);
      await _loadMedicines();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${medicine.name} deleted')));
      }
    }
  }

  Future<void> _toggleReminders(MedicineData medicine) async {
    final updated = await _medicineService.toggleReminders(
      medicine.id,
      !medicine.remindersEnabled,
    );

    if (updated.remindersEnabled) {
      await _notificationService.scheduleMedicineReminders(updated);
    } else {
      await _notificationService.cancelMedicineReminders(updated.id);
    }

    await _loadMedicines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Medicines',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your current medications and schedules.',
              style: TextStyle(fontSize: 16, color: AppColors.muted),
            ),
            const SizedBox(height: 24),

            // Search and Add Button Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search medicines',
                      hintStyle: TextStyle(color: AppColors.muted),
                      prefixIcon: Icon(Icons.search, color: AppColors.muted),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _showAddMedicineModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Add medicine',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Content Area
            Expanded(
              child: filteredMedicines.isEmpty
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          medicines.isEmpty
                              ? 'No medicines yet. Click "Add medicine" to create one.'
                              : 'No medicines found matching your search.',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.muted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredMedicines.length,
                      itemBuilder: (context, index) {
                        final medicine = filteredMedicines[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.medication,
                                      color: AppColors.primary,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          medicine.name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.text,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          medicine.schedule,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _showAddMedicineModal(
                                          medicineToEdit: medicine,
                                        );
                                      } else if (value == 'delete') {
                                        _deleteMedicine(medicine);
                                      } else if (value == 'toggle') {
                                        _toggleReminders(medicine);
                                      }
                                    },
                                    itemBuilder: (BuildContext context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.edit,
                                              color: AppColors.primary,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'toggle',
                                        child: Row(
                                          children: [
                                            Icon(
                                              medicine.remindersEnabled
                                                  ? Icons.notifications_off
                                                  : Icons.notifications_on,
                                              color: AppColors.warning,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              medicine.remindersEnabled
                                                  ? 'Disable Reminders'
                                                  : 'Enable Reminders',
                                            ),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_outline,
                                              color: AppColors.danger,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Delete'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Divider(color: AppColors.border),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                Icons.restaurant,
                                'Meal timing',
                                medicine.mealTiming,
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.access_time,
                                'Times per day',
                                '${medicine.timesPerDay}x daily',
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(
                                Icons.schedule,
                                'Scheduled times',
                                medicine.times
                                    .where((t) => t.isNotEmpty)
                                    .join(', '),
                              ),
                              if (medicine.startDate != null) ...[
                                const SizedBox(height: 8),
                                _buildInfoRow(
                                  Icons.calendar_today,
                                  'Duration',
                                  '${_formatDate(medicine.startDate!)} - ${medicine.endDate != null ? _formatDate(medicine.endDate!) : 'Ongoing'}',
                                ),
                              ],
                              if (medicine.remindersEnabled) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.notifications_active,
                                      size: 16,
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Reminders enabled',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: AppColors.text),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

// Modal Bottom Sheet for Adding Medicine
class AddMedicineModal extends StatefulWidget {
  final Function(MedicineData) onSave;
  final MedicineService medicineService;
  final NotificationService notificationService;
  final MedicineData? medicineToEdit;

  const AddMedicineModal({
    super.key,
    required this.onSave,
    required this.medicineService,
    required this.notificationService,
    this.medicineToEdit,
  });

  @override
  State<AddMedicineModal> createState() => _AddMedicineModalState();
}

class _AddMedicineModalState extends State<AddMedicineModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _scheduleController = TextEditingController();
  final List<TextEditingController> _timeControllers = [
    TextEditingController(),
  ];

  String _mealTiming = 'Before meal';
  int _timesPerDay = 1;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _remindersEnabled = true;

  @override
  void initState() {
    super.initState();
    // If editing, populate fields with existing data
    if (widget.medicineToEdit != null) {
      final medicine = widget.medicineToEdit!;
      _nameController.text = medicine.name;
      _scheduleController.text = medicine.schedule;
      _mealTiming = medicine.mealTiming;
      _timesPerDay = medicine.timesPerDay;
      _startDate = medicine.startDate;
      _endDate = medicine.endDate;
      _remindersEnabled = medicine.remindersEnabled;

      // Clear and populate time controllers
      for (var controller in _timeControllers) {
        controller.dispose();
      }
      _timeControllers.clear();
      for (final time in medicine.times) {
        _timeControllers.add(TextEditingController(text: time));
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _scheduleController.dispose();
    for (var controller in _timeControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateTimesPerDay(int times) {
    setState(() {
      _timesPerDay = times;

      if (_timeControllers.length < times) {
        for (int i = _timeControllers.length; i < times; i++) {
          _timeControllers.add(TextEditingController());
        }
      } else if (_timeControllers.length > times) {
        for (int i = _timeControllers.length - 1; i >= times; i--) {
          _timeControllers[i].dispose();
          _timeControllers.removeAt(i);
        }
      }
    });
  }

  Future<void> _selectTime(int index) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        _timeControllers[index].text = time.format(context);
      });
    }
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        if (isStartDate) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  void _saveMedicine() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter medicine name')),
      );
      return;
    }

    // Get current user ID
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('❌ User not authenticated')));
      return;
    }

    final medicineData = MedicineData(
      id: widget.medicineToEdit?.id,
      userId: currentUser.uid,
      name: _nameController.text,
      schedule: _scheduleController.text.isEmpty
          ? 'Not specified'
          : _scheduleController.text,
      mealTiming: _mealTiming,
      timesPerDay: _timesPerDay,
      times: _timeControllers.map((c) => c.text).toList(),
      startDate: _startDate,
      endDate: _endDate,
      remindersEnabled: _remindersEnabled,
      createdAt: widget.medicineToEdit?.createdAt,
    );

    widget.onSave(medicineData);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.medicineToEdit != null
                          ? 'Edit medicine'
                          : 'Add medicine',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Name'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        decoration: _buildInputDecoration(''),
                      ),
                      const SizedBox(height: 24),
                      _buildLabel('Schedule'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _scheduleController,
                        decoration: _buildInputDecoration('e.g., twice daily'),
                      ),
                      const SizedBox(height: 24),
                      _buildLabel('Meal timing'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _mealTiming,
                        decoration: _buildInputDecoration(''),
                        items:
                            [
                                  'Before meal',
                                  'After meal',
                                  'With meal',
                                  'Any time',
                                ]
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _mealTiming = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      _buildLabel('Times per day'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: _timesPerDay,
                        decoration: _buildInputDecoration(''),
                        items: [1, 2, 3, 4]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value.toString()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _updateTimesPerDay(value);
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      ..._buildTimeFields(),
                      _buildLabel('Start date'),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _selectDate(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _startDate != null
                                    ? '${_startDate!.month}/${_startDate!.day}/${_startDate!.year}'
                                    : 'mm / dd / yyyy',
                                style: TextStyle(
                                  color: _startDate != null
                                      ? AppColors.text
                                      : AppColors.muted,
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today,
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildLabel('End date'),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _selectDate(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _endDate != null
                                    ? '${_endDate!.month}/${_endDate!.day}/${_endDate!.year}'
                                    : 'mm / dd / yyyy',
                                style: TextStyle(
                                  color: _endDate != null
                                      ? AppColors.text
                                      : AppColors.muted,
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today,
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Medicine Reminders',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Receive push notifications at scheduled times',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.mutedDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _remindersEnabled,
                              onChanged: (value) {
                                setState(() {
                                  _remindersEnabled = value;
                                });
                              },
                              activeThumbColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveMedicine,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            widget.medicineToEdit != null
                                ? 'Update Medicine'
                                : 'Save Medicine',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.muted),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  List<Widget> _buildTimeFields() {
    List<Widget> timeFields = [];

    for (int i = 0; i < _timesPerDay; i++) {
      timeFields.addAll([
        _buildLabel('Time #${i + 1}'),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectTime(i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _timeControllers[i].text.isEmpty
                      ? '--:-- --'
                      : _timeControllers[i].text,
                  style: TextStyle(
                    color: _timeControllers[i].text.isEmpty
                        ? AppColors.muted
                        : AppColors.text,
                    fontSize: 16,
                  ),
                ),
                const Icon(Icons.access_time, color: AppColors.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ]);
    }

    return timeFields;
  }
}
