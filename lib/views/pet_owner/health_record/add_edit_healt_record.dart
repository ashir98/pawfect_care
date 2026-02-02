// // views/pets/health/add_edit_health_record_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:pawfect_care/controllers/health_record_controller.dart';
// import 'package:pawfect_care/models/pet_model.dart';
// import 'package:pawfect_care/models/health_record_model.dart';

// class AddEditHealthRecordScreen extends StatefulWidget {
//   final Pet pet;
//   final HealthRecord? record;

//   const AddEditHealthRecordScreen({
//     super.key,
//     required this.pet,
//     this.record,
//   });

//   @override
//   State<AddEditHealthRecordScreen> createState() => _AddEditHealthRecordScreenState();
// }

// class _AddEditHealthRecordScreenState extends State<AddEditHealthRecordScreen> {
//   final _formKey = GlobalKey<FormState>();
  
//   String _recordType = 'Vaccination';
//   DateTime _visitDate = DateTime.now();
//   DateTime _nextDueDate = DateTime.now().add(const Duration(days: 30));
//   String _recordName = '';

//   @override
//   void initState() {
//     super.initState();
//     if (widget.record != null) {
//       _recordType = widget.record!.recordType;
//       _visitDate = widget.record!.visitDate;
//       _nextDueDate = widget.record!.nextDueDate;
//       // For pet owners, we'll use diagnosis field to store the record name
//       _recordName = widget.record!.diagnosis;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.record == null ? 'Add Health Record' : 'Edit Health Record'),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               // Record Type Dropdown
//               DropdownButtonFormField<String>(
//                 value: _recordType,
//                 decoration: const InputDecoration(
//                   labelText: 'Record Type*',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.category),
//                 ),
//                 items: ['Vaccination', 'Deworming', 'Allergy'].map((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Text(value),
//                   );
//                 }).toList(),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please select record type';
//                   }
//                   return null;
//                 },
//                 onChanged: (value) {
//                   setState(() {
//                     _recordType = value!;
//                   });
//                 },
//               ),
//               const SizedBox(height: 16),

//               // Record Name/Description
//               TextFormField(
//                 decoration: const InputDecoration(
//                   labelText: 'Record Name/Description*',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.title),
//                   hintText: 'e.g., Rabies Vaccine, Flea Treatment, etc.',
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter record name';
//                   }
//                   return null;
//                 },
//                 onChanged: (value) {
//                   setState(() {
//                     _recordName = value;
//                   });
//                 },
//                 initialValue: _recordName,
//               ),
//               const SizedBox(height: 16),

//               // Visit Date
//               _buildDateField(
//                 label: 'Visit Date*',
//                 currentDate: _visitDate,
//                 onDateSelected: (date) {
//                   setState(() {
//                     _visitDate = date;
//                   });
//                 },
//               ),
//               const SizedBox(height: 16),

//               // Next Due Date
//               _buildDateField(
//                 label: 'Next Due Date*',
//                 currentDate: _nextDueDate,
//                 onDateSelected: (date) {
//                   setState(() {
//                     _nextDueDate = date;
//                   });
//                 },
//               ),
//               const SizedBox(height: 24),

//               // Info Text
//               const Card(
//                 color: Colors.blueAccent,
//                 child: Padding(
//                   padding: EdgeInsets.all(12.0),
//                   child: Text(
//                     'Note: Detailed diagnosis and prescription information can only be added by veterinarians during appointments.',
//                     style: TextStyle(color: Colors.white, fontSize: 12),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Submit Button
//               Consumer<HealthRecordController>(
//                 builder: (context, controller, child) {
//                   return ElevatedButton(
//                     onPressed: controller.isLoading ? null : _submitForm,
//                     style: ElevatedButton.styleFrom(
//                       minimumSize: const Size(double.infinity, 50),
//                     ),
//                     child: controller.isLoading
//                         ? const CircularProgressIndicator()
//                         : Text(widget.record == null ? 'Add Record' : 'Update Record'),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDateField({
//     required String label,
//     required DateTime currentDate,
//     required Function(DateTime) onDateSelected,
//   }) {
//     return InkWell(
//       onTap: () async {
//         final selectedDate = await showDatePicker(
//           context: context,
//           initialDate: currentDate,
//           firstDate: DateTime(2000),
//           lastDate: DateTime(2100),
//         );
//         if (selectedDate != null) {
//           onDateSelected(selectedDate);
//         }
//       },
//       child: InputDecorator(
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//           prefixIcon: const Icon(Icons.calendar_today),
//         ),
//         child: Text(
//           '${currentDate.day}/${currentDate.month}/${currentDate.year}',
//           style: const TextStyle(fontSize: 16),
//         ),
//       ),
//     );
//   }

//   void _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       final controller = context.read<HealthRecordController>();
      
//       final record = HealthRecord(
//         recordId: widget.record?.recordId ?? '',
//         petId: widget.pet.petId,
//         veterinarianId: '', // Empty for pet owner records
//         visitDate: _visitDate,
//         recordType: _recordType,
//         diagnosis: _recordName, // Using diagnosis field to store record name
//         prescription: '', // Empty for pet owner records
//         notes: null, // No notes for pet owner records
//         nextDueDate: _nextDueDate,
//         fileUrls: null,
//       );

//       bool success;
//       if (widget.record == null) {
//         success = await controller.addHealthRecord(record);
//       } else {
//         success = await controller.updateHealthRecord(record);
//       }

//       if (success && context.mounted) {
//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(widget.record == null 
//                 ? 'Health record added successfully' 
//                 : 'Health record updated successfully'),
//           ),
//         );
//       } else if (!success && context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(controller.error)),
//         );
//       }
//     }
//   }
// }