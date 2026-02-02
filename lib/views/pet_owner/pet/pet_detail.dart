// views/pets/pet_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/health_record_model.dart';
import 'package:pawfect_care/views/pet_owner/pet/edit_pet.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/controllers/health_record_controller.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHealthRecords();
    });
  }

  void _loadHealthRecords() {
    final healthRecordController = Provider.of<HealthRecordController>(context, listen: false);
    healthRecordController.loadPetHealthRecords(widget.pet.petId);
  }

  @override
  Widget build(BuildContext context) {
    final healthRecordController = Provider.of<HealthRecordController>(context);
    final authController = Provider.of<AuthController>(context);
    final currentUser = authController.getUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.white,
        title: Text(
          widget.pet.name,
          style: TextStyle(fontWeight: FontWeight.w600,color: AppTheme.primaryColor),
        ),
        centerTitle: true,
        actions: [
          if (currentUser != null && currentUser.id == widget.pet.ownerId)
          IconButton(
            icon: Icon(Iconsax.edit_2,color: AppTheme.primaryColor,),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AddEditPetScreen(ownerId: widget.pet.ownerId, pet: widget.pet),
              ),
            ),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Theme.of(context).primaryColor,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Theme.of(context).primaryColor,
                tabs: [
                  Tab(
                    icon: Icon(Iconsax.profile_2user, size: 20),
                    text: 'Details',
                  ),
                  Tab(
                    icon: Icon(Iconsax.health, size: 20),
                    text: 'Health Records',
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPetDetailsTab(),
                  _buildHealthRecordsTab(healthRecordController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
  width: 120,
  height: 120,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(
      colors: [AppTheme.primaryColor.withAlpha(150), AppTheme.secondaryColor.withAlpha(150)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
  child: Padding(
    padding: const EdgeInsets.all(3), // This creates the border width
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white, // Background color inside the border
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: widget.pet.photoUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: widget.pet.photoUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Center(
                  child: Icon(
                    Iconsax.pet,
                    size: 40,
                    color: Colors.grey.shade300,
                  ),
                ),
                errorWidget: (context, url, error) => Center(
                  child: Icon(
                    Iconsax.pet,
                    size: 40,
                    color: Colors.grey.shade300,
                  ),
                ),
              )
            : Center(
                child: Icon(
                  Iconsax.pet,
                  size: 40,
                  color: Colors.grey.shade300,
                ),
              ),
      ),
    ),
  ),
),
          ),
          const SizedBox(height: 24),
          _buildInfoCard(
            title: 'Basic Information',
            icon: Iconsax.profile_2user,
            children: [
              _buildInfoRow(Iconsax.pet, 'Name', widget.pet.name),
              _buildInfoRow(Iconsax.category, 'Species', widget.pet.species),
              _buildInfoRow(Iconsax.d_cube_scan, 'Breed', widget.pet.breed),
              _buildInfoRow(Iconsax.cake, 'Age', '${widget.pet.age} years'),
              _buildInfoRow(
                widget.pet.gender.toLowerCase() == 'male' ? Iconsax.man : Iconsax.woman,
                'Gender',
                widget.pet.gender,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            title: 'Health Information',
            icon: Iconsax.health,
            children: [
              _buildInfoRowWithColor(
                Iconsax.status_up,
                'Status',
                widget.pet.healthStatus,
                _getHealthStatusColor(widget.pet.healthStatus),
              ),
              _buildInfoRow(Iconsax.calendar, 'Last Updated', _formatDate(widget.pet.createdAt)),
            ],
          ),
          const SizedBox(height: 16),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildHealthRecordsTab(HealthRecordController controller) {
    if (controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
            ),
            SizedBox(height: 16),
            Text(
              'Loading health records...',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    if (controller.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Error loading records',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              controller.error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadHealthRecords,
              icon: Icon(Iconsax.refresh, size: 18),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.healthRecords.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.health, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'No health records found',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            SizedBox(height: 8),
            Text(
              'Health records will appear here after veterinary visits',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadHealthRecords();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.healthRecords.length,
        itemBuilder: (context, index) {
          final record = controller.healthRecords[index];
          return PetHealthRecordCard(healthRecord: record);
        },
      ),
    );
  }

  Widget _buildInfoCard({required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      color: AppTheme.primaryColor.withAlpha(30),
        elevation: 5,
        shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).primaryColor),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithColor(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                SizedBox(height: 2),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final authController = Provider.of<AuthController>(context);
    final currentUser = authController.getUser;
    
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showDeleteDialog(context),
            icon: Icon(Iconsax.trash, size: 18),
            label: Text('Delete Pet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AddEditPetScreen(ownerId: widget.pet.ownerId, pet: widget.pet),
              ),
            ),
            icon: Icon(Iconsax.edit_2, size: 18),
            label: Text('Edit'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Pet', style: TextStyle(fontWeight: FontWeight.w600)),
        content: Text(
            'Are you sure you want to delete ${widget.pet.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final controller = context.read<PetController>();
              final success = await controller.deletePet(widget.pet.petId);
              if (success && context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pet deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(controller.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getHealthStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'sick':
        return Colors.orange;
      case 'critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}

class PetHealthRecordCard extends StatelessWidget {
  final HealthRecord healthRecord;

  const PetHealthRecordCard({super.key, required this.healthRecord});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.primaryColor.withAlpha(30),
        elevation: 5,
        shadowColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 16),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRecordTypeColor(healthRecord.recordType),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    healthRecord.recordType,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  _formatDateTime(healthRecord.visitDate),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
            SizedBox(height: 12),
            _buildRecordItem(Iconsax.document, 'Diagnosis', healthRecord.diagnosis),
            SizedBox(height: 8),
            _buildRecordItem(Iconsax.health, 'Prescription', healthRecord.prescription),
            if (healthRecord.notes != null && healthRecord.notes!.isNotEmpty) ...[
              SizedBox(height: 8),
              _buildRecordItem(Iconsax.note, 'Notes', healthRecord.notes!),
            ],
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Iconsax.calendar_1, size: 16, color: Colors.grey.shade600),
                SizedBox(width: 6),
                Text(
                  'Next due: ${_formatDateTime(healthRecord.nextDueDate)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: healthRecord.nextDueDate.isBefore(DateTime.now())
                        ? Colors.red
                        : Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getRecordTypeColor(String recordType) {
    switch (recordType.toLowerCase()) {
      case 'vaccination':
        return Colors.green;
      case 'deworming':
        return Colors.orange;
      case 'allergy':
        return Colors.red;
      case 'surgery':
        return Colors.purple;
      case 'dental':
        return Colors.blue;
      case 'emergency':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }
}