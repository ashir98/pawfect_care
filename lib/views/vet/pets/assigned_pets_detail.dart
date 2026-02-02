// views/vet/assigned_pets/pet_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/views/vet/health_record/add_health_record.dart';
import 'package:pawfect_care/views/vet/health_record/health_record.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:pawfect_care/controllers/health_record_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class AssignedPetDetailScreen extends StatefulWidget {
  final Pet pet;

  const AssignedPetDetailScreen({super.key, required this.pet});

  @override
  State<AssignedPetDetailScreen> createState() => _AssignedPetDetailScreenState();
}

class _AssignedPetDetailScreenState extends State<AssignedPetDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final healthRecordController = Provider.of<HealthRecordController>(context, listen: false);
      healthRecordController.loadPetHealthRecords(widget.pet.petId);
    });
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
        title: Text(
          widget.pet.name,
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: AppTheme.primaryColor,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.onPrimaryColor,
          labelColor: AppTheme.onPrimaryColor,
          unselectedLabelColor: AppTheme.onPrimaryColor.withOpacity(0.7),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.profile_2user, size: 18),
                  SizedBox(width: 8),
                  Text('Profile'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.health, size: 18),
                  SizedBox(width: 8),
                  Text('Health Records'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(),
          _buildHealthRecordsTab(),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Pet Photo
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2), width: 3),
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
                          color: AppTheme.primaryColor.withOpacity(0.5),
                        ),
                      ),
                      errorWidget: (context, url, error) => Center(
                        child: Icon(
                          Iconsax.pet,
                          size: 40,
                          color: AppTheme.primaryColor.withOpacity(0.5),
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Iconsax.pet,
                        size: 40,
                        color: AppTheme.primaryColor.withOpacity(0.5),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Pet Information
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pet Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.onBackgroundColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(Iconsax.pet, 'Name', widget.pet.name),
                  _buildInfoRow(Iconsax.category, 'Species', widget.pet.species),
                  _buildInfoRow(Iconsax.d_cube_scan, 'Breed', widget.pet.breed),
                  _buildInfoRow(Iconsax.cake, 'Age', '${widget.pet.age} years'),
                  _buildInfoRow(
                    widget.pet.gender.toLowerCase() == 'male' ? Iconsax.man : Iconsax.woman,
                    'Gender',
                    widget.pet.gender,
                  ),
                  _buildInfoRowWithColor(
                    Iconsax.health,
                    'Health Status',
                    widget.pet.healthStatus,
                    _getHealthStatusColor(widget.pet.healthStatus),
                  ),
                  _buildInfoRow(Iconsax.profile_2user, 'Owner ID', widget.pet.ownerId),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.onBackgroundColor.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onBackgroundColor,
                  ),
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.onBackgroundColor.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: 2),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

  Widget _buildHealthRecordsTab() {
    return Column(
      children: [
        // Add Health Record Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddHealthRecordScreen(pet: widget.pet),
                  ),
                );
              },
              icon: Icon(Iconsax.add, size: 20),
              label: Text('Add Health Record'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),

        // Health Records List
        Expanded(
          child: HealthRecordsScreen(petId: widget.pet.petId),
        ),
      ],
    );
  }
}