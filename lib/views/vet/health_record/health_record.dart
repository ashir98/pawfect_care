// views/vet/health_record/health_records_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/health_record_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/health_record_model.dart';
import 'package:intl/intl.dart';

class HealthRecordsScreen extends StatefulWidget {
  final String? petId; // Optional: filter by pet

  const HealthRecordsScreen({super.key, this.petId});

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHealthRecords();
    });
  }

  void _loadHealthRecords() {
    final healthRecordController = Provider.of<HealthRecordController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);

    if (widget.petId != null) {
      healthRecordController.loadPetHealthRecords(widget.petId!);
    } else {
      final vetId = authController.getUser?.id ?? '';
      if (vetId.isNotEmpty) {
        healthRecordController.loadVeterinarianHealthRecords(vetId);
      }
    }
  }

@override
Widget build(BuildContext context) {
  return Consumer<HealthRecordController>(
    builder: (context, healthRecordController, child) {
      return Scaffold(
       
        body: _buildBody(healthRecordController),
      );
    },
  );
}
  Widget _buildBody(HealthRecordController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${controller.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadHealthRecords,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (controller.healthRecords.isEmpty) {
      return const Center(
        child: Text(
          'No health records found',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.healthRecords.length,
      itemBuilder: (context, index) {
        final record = controller.healthRecords[index];
        return HealthRecordCard(healthRecord: record);
      },
    );
  }
}

class HealthRecordCard extends StatelessWidget {
  final HealthRecord healthRecord;

  const HealthRecordCard({super.key, required this.healthRecord});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  healthRecord.recordType,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  _formatDateTime(healthRecord.visitDate),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Diagnosis: ${healthRecord.diagnosis}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text('Prescription: ${healthRecord.prescription}'),
            if (healthRecord.notes != null) ...[
              const SizedBox(height: 8),
              Text('Notes: ${healthRecord.notes}'),
            ],
            const SizedBox(height: 8),
            Text(
              'Next Due: ${_formatDateTime(healthRecord.nextDueDate)}',
              style: TextStyle(
                color: healthRecord.nextDueDate.isBefore(DateTime.now())
                    ? Colors.red
                    : Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }
}