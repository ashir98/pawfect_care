// views/vet/health_record/add_health_record_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/health_record_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/health_record_model.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:iconsax/iconsax.dart';

class AddHealthRecordScreen extends StatefulWidget {
  final Pet pet;

  const AddHealthRecordScreen({super.key, required this.pet});

  @override
  State<AddHealthRecordScreen> createState() => _AddHealthRecordScreenState();
}

class _AddHealthRecordScreenState extends State<AddHealthRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _recordType = 'General';
  DateTime _visitDate = DateTime.now();
  DateTime? _nextDueDate;

  final List<String> _recordTypes = [
    'General',
    'Vaccination',
    'Deworming',
    'Allergy',
    'Surgery',
    'Dental',
    'Emergency',
    'Check-up',
    'Follow-up',
  ];

  @override
  void initState() {
    super.initState();
    _visitDate = DateTime.now();
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final healthRecordController = Provider.of<HealthRecordController>(context);
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.onPrimaryColor,
        title: const Text(
          'Add Health Record',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pet Information
                _buildPetInfoCard(),
                const SizedBox(height: 24),

                // Record Type
                _buildRecordTypeDropdown(),
                const SizedBox(height: 16),

                // Visit Date
                // Visit Date - Only update if date is not null
                _buildDatePicker(
                  'Visit Date',
                  _visitDate,
                  (date) {
                    if (date != null) {
                      setState(() => _visitDate = date);
                    }
                  },
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                ),
                const SizedBox(height: 16),

                // Next Due Date - Only update if date is not null
                _buildDatePicker(
                  'Next Due Date (Optional)',
                  _nextDueDate,
                  (date) {
                    if (date != null) {
                      setState(() => _nextDueDate = date);
                    }
                  },
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  isOptional: true,
                ),
                const SizedBox(height: 16),

                // Diagnosis
                TextFormField(
                  controller: _diagnosisController,
                  decoration: InputDecoration(
                    labelText: 'Diagnosis *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(
                      Iconsax.health,
                      color: AppTheme.primaryColor,
                    ),
                    hintText: 'Enter the medical diagnosis',
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter diagnosis';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Prescription
                TextFormField(
                  controller: _prescriptionController,
                  decoration: InputDecoration(
                    labelText: 'Prescription *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(
                      Iconsax.like_shapes,
                      color: AppTheme.primaryColor,
                    ),
                    hintText: 'Enter prescribed medication/treatment',
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter prescription';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Notes
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: 'Additional Notes (Optional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(
                      Iconsax.note_text,
                      color: AppTheme.primaryColor,
                    ),
                    hintText: 'Any additional observations or recommendations',
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: healthRecordController.isLoading
                        ? null
                        : () => _submitForm(
                            healthRecordController,
                            authController,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.onPrimaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: healthRecordController.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.onPrimaryColor,
                            ),
                          )
                        : const Text(
                            'Save Health Record',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                // Error Message
                if (healthRecordController.error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.errorColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Iconsax.warning_2,
                            color: AppTheme.errorColor,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              healthRecordController.error,
                              style: TextStyle(
                                color: AppTheme.errorColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPetInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Iconsax.pet, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Pet Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPetInfoRow('Name', widget.pet.name),
          _buildPetInfoRow('Species', widget.pet.species),
          _buildPetInfoRow('Breed', widget.pet.breed),
          _buildPetInfoRow('Age', '${widget.pet.age} years'),
          _buildPetInfoRow('Gender', widget.pet.gender),
          _buildPetInfoRow('Health Status', widget.pet.healthStatus),
        ],
      ),
    );
  }

  Widget _buildPetInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceColor.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.onSurfaceColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordTypeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _recordType,
      decoration: InputDecoration(
        labelText: 'Record Type *',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(Iconsax.category_2, color: AppTheme.primaryColor),
        filled: true,
        fillColor: AppTheme.surfaceColor,
      ),
      items: _recordTypes.map((String type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type, style: TextStyle(color: AppTheme.onSurfaceColor)),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _recordType = newValue!;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select record type';
        }
        return null;
      },
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? selectedDate,
    ValueChanged<DateTime?> onDateSelected, {
    required DateTime firstDate,
    required DateTime lastDate,
    bool isOptional = false,
  }) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: firstDate,
          lastDate: lastDate,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: AppTheme.primaryColor,
                  onPrimary: AppTheme.onPrimaryColor,
                  surface: AppTheme.surfaceColor,
                  onSurface: AppTheme.onSurfaceColor,
                ),
              ),
              child: child!,
            );
          },
        );
        onDateSelected(date);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: isOptional ? label : '$label *',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: Icon(Iconsax.calendar, color: AppTheme.primaryColor),
          filled: true,
          fillColor: AppTheme.surfaceColor,
        ),
        child: Text(
          selectedDate != null
              ? _formatDateTime(selectedDate)
              : isOptional
              ? 'Select date (optional)'
              : 'Select date',
          style: TextStyle(
            color: selectedDate != null
                ? AppTheme.onSurfaceColor
                : Colors.grey.shade500,
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Future<void> _submitForm(
    HealthRecordController healthRecordController,
    AuthController authController,
  ) async {
    if (_formKey.currentState!.validate()) {
      final vetId = authController.getUser?.id;
      if (vetId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please login first'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }

      final healthRecord = HealthRecord(
        recordId: '',
        petId: widget.pet.petId,
        veterinarianId: vetId,
        visitDate: _visitDate,
        recordType: _recordType,
        diagnosis: _diagnosisController.text,
        prescription: _prescriptionController.text,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        nextDueDate: _nextDueDate ?? _calculateDefaultNextDueDate(),
        fileUrls: null,
      );

      final success = await healthRecordController.createHealthRecord(
        healthRecord,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Health record created successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to create health record: ${healthRecordController.error}',
            ),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  DateTime _calculateDefaultNextDueDate() {
    // Default to 30 days from visit date for most record types
    // Adjust based on record type if needed
    switch (_recordType) {
      case 'Vaccination':
        return _visitDate.add(
          const Duration(days: 365),
        ); // 1 year for vaccinations
      case 'Deworming':
        return _visitDate.add(
          const Duration(days: 90),
        ); // 3 months for deworming
      case 'Dental':
        return _visitDate.add(const Duration(days: 180)); // 6 months for dental
      default:
        return _visitDate.add(const Duration(days: 30)); // 30 days for general
    }
  }
}
