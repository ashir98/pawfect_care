// // views/pets/health/health_record_list_screen.dart
// import 'package:flutter/material.dart';
// import 'package:pawfect_care/views/pet_owner/health_record/add_edit_healt_record.dart';
// import 'package:provider/provider.dart';
// import 'package:pawfect_care/controllers/health_record_controller.dart';
// import 'package:pawfect_care/models/pet_model.dart';
// import 'package:pawfect_care/models/health_record_model.dart';

// class HealthRecordListScreen extends StatefulWidget {
//   final Pet pet;

//   const HealthRecordListScreen({super.key, required this.pet});

//   @override
//   State<HealthRecordListScreen> createState() => _HealthRecordListScreenState();
// }

// class _HealthRecordListScreenState extends State<HealthRecordListScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<HealthRecordController>().loadHealthRecords(widget.pet.petId);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       floatingActionButton: FloatingActionButton(
//         onPressed: () => Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => AddEditHealthRecordScreen(pet: widget.pet),
//           ),
//         ),
//         child: const Icon(Icons.add),
//       ),
//       body: Consumer<HealthRecordController>(
//         builder: (context, controller, child) {
//           if (controller.isLoading && controller.healthRecords.isEmpty) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (controller.error.isNotEmpty) {
//             print(controller.error);
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text('Error: ${controller.error}'),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: () => controller.loadHealthRecords(widget.pet.petId),
//                     child: const Text('Retry'),
//                   ),
//                 ],
//               ),
//             );
//           }

//           if (controller.healthRecords.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.medical_services, size: 64, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   const Text('No health records yet'),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Add your first health record to track ${widget.pet.name}\'s health',
//                     style: Theme.of(context).textTheme.bodySmall,
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => AddEditHealthRecordScreen(pet: widget.pet),
//                       ),
//                     ),
//                     child: const Text('Add Health Record'),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return Column(
//             children: [
//               _buildSummaryCards(controller),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: controller.healthRecords.length,
//                   itemBuilder: (context, index) {
//                     final record = controller.healthRecords[index];
//                     return _HealthRecordListItem(
//                       record: record,
//                       onTap: () => _showRecordDetails(context, record),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildSummaryCards(HealthRecordController controller) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Row(
//         children: [
//           Expanded(
//             child: _buildSummaryCard(
//               title: 'Total Records',
//               value: controller.recordsCount.toString(),
//               color: Colors.blue,
//               icon: Icons.list,
//             ),
//           ),
//           Expanded(
//             child: _buildSummaryCard(
//               title: 'Due Soon',
//               value: controller.getDueSoonRecords().length.toString(),
//               color: Colors.orange,
//               icon: Icons.notifications_active,
//             ),
//           ),
//           Expanded(
//             child: _buildSummaryCard(
//               title: 'Overdue',
//               value: controller.getOverdueRecords().length.toString(),
//               color: Colors.red,
//               icon: Icons.warning,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSummaryCard({required String title, required String value, required Color color, required IconData icon}) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Column(
//           children: [
//             Icon(icon, color: color),
//             const SizedBox(height: 4),
//             Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
//             Text(title, style: const TextStyle(fontSize: 12)),
//           ],
//         ),
//       ),
//     );
//   }

//   // Add these helper methods to the _HealthRecordListScreenState class
//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   Widget _buildDueDateStatus(DateTime nextDueDate) {
//     final now = DateTime.now();
//     if (nextDueDate.isBefore(now)) {
//       return Text(
//         'Overdue since ${_formatDate(nextDueDate)}',
//         style: const TextStyle(color: Colors.red, fontSize: 12),
//       );
//     } else if (nextDueDate.difference(now).inDays <= 30) {
//       return Text(
//         'Due in ${nextDueDate.difference(now).inDays} days',
//         style: const TextStyle(color: Colors.orange, fontSize: 12),
//       );
//     }
//     return Text(
//       'Next due: ${_formatDate(nextDueDate)}',
//       style: const TextStyle(fontSize: 12),
//     );
//   }

//   void _showRecordDetails(BuildContext context, HealthRecord record) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(record.recordType),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('Date: ${_formatDate(record.visitDate)}'),
//               const SizedBox(height: 8),
//               if (record.diagnosis.isNotEmpty) Text('Diagnosis: ${record.diagnosis}'),
//               if (record.prescription.isNotEmpty) Text('Prescription: ${record.prescription}'),
//               if (record.notes != null && record.notes!.isNotEmpty) Text('Notes: ${record.notes}'),
//               const SizedBox(height: 8),
//               Text('Next Due: ${_formatDate(record.nextDueDate)}'),
//               _buildDueDateStatus(record.nextDueDate),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _HealthRecordListItem extends StatelessWidget {
//   final HealthRecord record;
//   final VoidCallback onTap;

//   const _HealthRecordListItem({
//     required this.record,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       child: ListTile(
//         leading: _getRecordTypeIcon(record.recordType),
//         title: Text(record.recordType, style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(_formatDate(record.visitDate)),
//             if (record.diagnosis.isNotEmpty) 
//               Text('Diagnosis: ${record.diagnosis}', maxLines: 1, overflow: TextOverflow.ellipsis),
//             _buildDueDateStatus(record.nextDueDate),
//           ],
//         ),
//         trailing: _getDueDateIndicator(record.nextDueDate),
//         onTap: onTap,
//       ),
//     );
//   }

//   Widget _getRecordTypeIcon(String recordType) {
//     switch (recordType) {
//       case 'Vaccination':
//         return const Icon(Icons.vaccines, color: Colors.green);
//       case 'Deworming':
//         return const Icon(Icons.medical_services, color: Colors.blue);
//       case 'Allergy':
//         return const Icon(Icons.medical_information, color: Colors.orange);
//       default:
//         return const Icon(Icons.medical_services, color: Colors.grey);
//     }
//   }

//   // Add these helper methods to the _HealthRecordListItem class as well
//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   Widget _buildDueDateStatus(DateTime nextDueDate) {
//     final now = DateTime.now();
//     if (nextDueDate.isBefore(now)) {
//       return Text(
//         'Overdue since ${_formatDate(nextDueDate)}',
//         style: const TextStyle(color: Colors.red, fontSize: 12),
//       );
//     } else if (nextDueDate.difference(now).inDays <= 30) {
//       return Text(
//         'Due in ${nextDueDate.difference(now).inDays} days',
//         style: const TextStyle(color: Colors.orange, fontSize: 12),
//       );
//     }
//     return Text(
//       'Next due: ${_formatDate(nextDueDate)}',
//       style: const TextStyle(fontSize: 12),
//     );
//   }

//   Widget _getDueDateIndicator(DateTime nextDueDate) {
//     final now = DateTime.now();
//     if (nextDueDate.isBefore(now)) {
//       return const Icon(Icons.warning, color: Colors.red);
//     } else if (nextDueDate.difference(now).inDays <= 7) {
//       return const Icon(Icons.notifications_active, color: Colors.orange);
//     }
//     return const Icon(Icons.calendar_today, color: Colors.green);
//   }
// }