// views/shelter/volunteer_donation_requests.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/contact_form.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/form_controller.dart';
import 'package:iconsax/iconsax.dart';

class ShelterVolunteerDonationScreen extends StatefulWidget {
  final String shelterId;

  const ShelterVolunteerDonationScreen({super.key, required this.shelterId});

  @override
  State<ShelterVolunteerDonationScreen> createState() => _ShelterVolunteerDonationScreenState();
}

class _ShelterVolunteerDonationScreenState extends State<ShelterVolunteerDonationScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _processingForms = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Volunteer & Donation Requests'),
        bottom: TabBar(
          dividerColor: Colors.transparent,
          indicatorColor: AppTheme.secondaryColor,
          unselectedLabelColor: Colors.white54,
          labelColor: Colors.white,
          controller: _tabController,
          tabs: const [
            Tab(text: 'Volunteers'),
            Tab(text: 'Donations'),
            Tab(text: 'Inquiries'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFormsTab(FormType.volunteer),
          _buildFormsTab(FormType.donation),
          _buildFormsTab(FormType.inquiry),
        ],
      ),
    );
  }

  Widget _buildFormsTab(FormType formType) {
    return StreamBuilder<List<ContactForm>>(
      stream: context.read<FormController>().getFormsForShelter(widget.shelterId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allForms = snapshot.data ?? [];
        final filteredForms = allForms.where((form) => form.formType == formType).toList();

        if (filteredForms.isEmpty) {
          return Center(
            child: Text(
              _getEmptyMessage(formType),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredForms.length,
          itemBuilder: (context, index) {
            final form = filteredForms[index];
            return _buildFormCard(context, form);
          },
        );
      },
    );
  }

  Widget _buildFormCard(BuildContext context, ContactForm form) {
    final isProcessing = _processingForms[form.id] ?? false;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with type and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor(form.formType).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(_getTypeIcon(form.formType), size: 16, color: _getTypeColor(form.formType)),
                      const SizedBox(width: 6),
                      Text(
                        _getTypeText(form.formType),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getTypeColor(form.formType),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(form.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(form.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(form.status),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // User Information
            _buildDetailRow('Name', form.userName),
            _buildDetailRow('Email', form.userEmail),
            if (form.userPhone.isNotEmpty) _buildDetailRow('Phone', form.userPhone),
            _buildDetailRow('Submitted', _formatDate(form.submittedAt)),

            // Subject
            if (form.subject.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Subject:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    form.subject,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ],
              ),

            // Message
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Message:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  form.message,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),

            // Response Notes (if available)
            if (form.responseNotes != null && form.responseNotes!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Your Response:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green),
                  ),
                  Text(
                    form.responseNotes!,
                    style: const TextStyle(fontSize: 14, color: Colors.green),
                  ),
                ],
              ),

            const SizedBox(height: 12),

            // Actions (only for pending requests)
            if (form.status == FormStatus.pending)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Archive Button
                  SizedBox(
                    width: 100,
                    child: OutlinedButton(
                      onPressed: isProcessing ? null : () => _archiveForm(context, form),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                      ),
                      child: isProcessing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Archive'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Respond Button
                  SizedBox(
                    width: 100,
                    child: ElevatedButton(
                      onPressed: isProcessing ? null : () => _respondToForm(context, form),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      child: isProcessing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Respond'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeText(FormType type) {
    switch (type) {
      case FormType.volunteer: return 'Volunteer';
      case FormType.donation: return 'Donation';
      case FormType.inquiry: return 'Inquiry';
      default: return 'Unknown';
    }
  }

  IconData _getTypeIcon(FormType type) {
    switch (type) {
      case FormType.volunteer: return Iconsax.activity;
      case FormType.donation: return Iconsax.heart;
      case FormType.inquiry: return Iconsax.message;
      default: return Iconsax.info_circle;
    }
  }

  Color _getTypeColor(FormType type) {
    switch (type) {
      case FormType.volunteer: return Colors.green;
      case FormType.donation: return Colors.orange;
      case FormType.inquiry: return Colors.blue;
      default: return Colors.grey;
    }
  }

  String _getStatusText(FormStatus status) {
    switch (status) {
      case FormStatus.pending: return 'Pending';
      case FormStatus.reviewed: return 'Reviewed';
      case FormStatus.responded: return 'Responded';
      case FormStatus.archived: return 'Archived';
      default: return 'Unknown';
    }
  }

  Color _getStatusColor(FormStatus status) {
    switch (status) {
      case FormStatus.pending: return Colors.orange;
      case FormStatus.reviewed: return Colors.blue;
      case FormStatus.responded: return Colors.green;
      case FormStatus.archived: return Colors.grey;
      default: return Colors.grey;
    }
  }

  String _getEmptyMessage(FormType type) {
    switch (type) {
      case FormType.volunteer: return 'No volunteer requests yet.';
      case FormType.donation: return 'No donation inquiries yet.';
      case FormType.inquiry: return 'No general inquiries yet.';
      default: return 'No requests found.';
    }
  }

  Future<void> _respondToForm(BuildContext context, ContactForm form) async {
    final formController = context.read<FormController>();
    final responseNotes = await showDialog<String>(
      context: context,
      builder: (ctx) => ResponseDialog(form: form),
    );

    if (responseNotes != null && responseNotes.isNotEmpty && mounted) {
      setState(() {
        _processingForms[form.id] = true;
      });

      try {
        final success = await formController.updateFormResponse(
          form.id,
          FormStatus.responded,
          responseNotes,
        );

        if (success) {
          _showSuccessMessage('Response sent successfully!');
        } else {
          _showErrorMessage(formController.getErrorMessage ?? 'Failed to send response');
        }
      } catch (e) {
        _showErrorMessage('Failed to respond: $e');
      } finally {
        if (mounted) {
          setState(() {
            _processingForms.remove(form.id);
          });
        }
      }
    }
  }

  Future<void> _archiveForm(BuildContext context, ContactForm form) async {
    final formController = context.read<FormController>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Request'),
        content: const Text('Are you sure you want to archive this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _processingForms[form.id] = true;
      });

      try {
        final success = await formController.updateFormResponse(
          form.id,
          FormStatus.archived,
          'Request archived by shelter',
        );

        if (success) {
          _showSuccessMessage('Request archived');
        } else {
          _showErrorMessage(formController.getErrorMessage ?? 'Failed to archive request');
        }
      } catch (e) {
        _showErrorMessage('Failed to archive: $e');
      } finally {
        if (mounted) {
          setState(() {
            _processingForms.remove(form.id);
          });
        }
      }
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class ResponseDialog extends StatefulWidget {
  final ContactForm form;

  const ResponseDialog({super.key, required this.form});

  @override
  State<ResponseDialog> createState() => _ResponseDialogState();
}

class _ResponseDialogState extends State<ResponseDialog> {
  final _responseController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Respond to ${_getFormTypeText(widget.form.formType)}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('From: ${widget.form.userName} (${widget.form.userEmail})'),
          const SizedBox(height: 8),
          const Text('Your Response:'),
          const SizedBox(height: 8),
          TextField(
            controller: _responseController,
            maxLines: 5,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter your response here...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed:  () => Navigator.pop(context, _responseController.text.trim()),
          child: const Text('Send Response'),
        ),
      ],
    );
  }

  String _getFormTypeText(FormType type) {
    switch (type) {
      case FormType.volunteer: return 'Volunteer';
      case FormType.donation: return 'Donation Request';
      case FormType.inquiry: return 'Inquiry';
      default: return 'Request';
    }
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }
}