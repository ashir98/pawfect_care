// views/shelter/adoption_requests_screen.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/adoption_controller.dart';
import 'package:pawfect_care/controllers/shelter_pet_controller.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/models/adoption_model.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/services/shelter_pet_service.dart';

class ShelterAdoptionRequestsScreen extends StatefulWidget {
  final String shelterId;

  const ShelterAdoptionRequestsScreen({super.key, required this.shelterId});

  @override
  State<ShelterAdoptionRequestsScreen> createState() => _ShelterAdoptionRequestsScreenState();
}

class _ShelterAdoptionRequestsScreenState extends State<ShelterAdoptionRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ShelterPetService _petService = ShelterPetService();
  final Map<String, bool> _processingAdoptions = {}; // Track processing state per adoption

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
        title: const Text('Adoption Requests'),
        bottom: TabBar(
          dividerColor: Colors.transparent,
          indicatorColor: AppTheme.secondaryColor,
          unselectedLabelColor: Colors.white54,
          labelColor: Colors.white,
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
      ),
      body: TabBarView(
        
        controller: _tabController,
        children: [
          _buildRequestsTab('requested'),
          _buildRequestsTab('approved'),
          _buildRequestsTab('rejected'),
        ],
      ),
    );
  }

  Widget _buildRequestsTab(String status) {
    return StreamBuilder<List<Adoption>>(
      stream: context.read<AdoptionController>().getAdoptionsForShelterStream(widget.shelterId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allAdoptions = snapshot.data ?? [];
        final filteredAdoptions = allAdoptions.where((adoption) => adoption.status == status).toList();

        if (filteredAdoptions.isEmpty) {
          return Center(
            child: Text(
              status == 'requested' 
                ? 'No pending adoption requests.'
                : status == 'approved'
                  ? 'No approved adoptions yet.'
                  : 'No rejected adoptions.',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredAdoptions.length,
          itemBuilder: (context, index) {
            final adoption = filteredAdoptions[index];
            return _buildAdoptionRequestCard(context, adoption);
          },
        );
      },
    );
  }

  Widget _buildAdoptionRequestCard(BuildContext context, Adoption adoption) {
    final isProcessing = _processingAdoptions[adoption.adoptionId] ?? false;
    
    return FutureBuilder<ShelterPetModel?>(
      future: _getPetDetails(adoption.petId),
      builder: (context, snapshot) {
        final pet = snapshot.data;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pet Info
                Row(
                  children: [
                    if (isLoading)
                      const CircleAvatar(radius: 25, child: CircularProgressIndicator())
                    else if (pet?.photoUrl != null)
                      CircleAvatar(
                        radius: 25,
                        backgroundImage: NetworkImage(pet!.photoUrl!),
                      )
                    else
                      const CircleAvatar(
                        radius: 25,
                        child: Icon(Icons.pets),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pet?.name ?? 'Unknown Pet',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (pet != null)
                            Text(
                              '${pet.species} • ${pet.breed}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Adoption Details
                _buildDetailRow('Requested by', 'User ID: ${adoption.adopterId}'),
                _buildDetailRow('Status', _getStatusText(adoption.status)),
                _buildDetailRow('Request Date', _formatDate(adoption.requestDate)),

                if (adoption.approvalDate != null)
                  _buildDetailRow('Approval Date', _formatDate(adoption.approvalDate!)),

                if (adoption.notes != null && adoption.notes!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        'Notes:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        adoption.notes!,
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                    ],
                  ),

                const SizedBox(height: 12),

                // Actions (only for pending requests)
                if (adoption.status == 'requested')
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Reject Button
                      SizedBox(
                        width: 100,
                        child: OutlinedButton(
                          onPressed: isProcessing || pet == null
                              ? null
                              : () => _rejectAdoption(context, adoption),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: isProcessing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Reject'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Approve Button
                      SizedBox(
                        width: 100,
                        child: ElevatedButton(
                          onPressed: isProcessing || pet == null
                              ? null
                              : () => _approveAdoption(context, adoption, pet),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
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
                              : const Text('Approve'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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

  String _getStatusText(String status) {
    switch (status) {
      case 'requested':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Future<void> _approveAdoption(BuildContext context, Adoption adoption, ShelterPetModel pet) async {
    final adoptionController = context.read<AdoptionController>();
    final shelterPetController = context.read<ShelterPetController>();
    final petController = context.read<PetController>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Adoption'),
        content: Text('Are you sure you want to approve the adoption of ${pet.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Approve'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _processingAdoptions[adoption.adoptionId] = true;
      });

      try {
        final adoptionSuccess = await adoptionController.updateAdoptionStatus(
          adoption.adoptionId, 
          'approved'
        );
        
        if (!adoptionSuccess) {
          _showErrorMessage('Failed to update adoption status: ${adoptionController.error}');
          return;
        }


        final shelterSuccess = await shelterPetController.markAsAdopted(pet.petId);
        
        if (!shelterSuccess) {
          _showErrorMessage('Failed to mark pet as adopted: ${shelterPetController.getErrorMessage}');
          return;
        }

        final transferSuccess = await petController.transferPetFromShelter(pet, adoption.adopterId);
        
        if (transferSuccess) {
          _showSuccessMessage('Adoption approved successfully!');
        } else {
          _showErrorMessage('Failed to transfer pet: ${petController.error}');
        }
      } catch (e) {
        _showErrorMessage('Failed to approve adoption: $e');
      } finally {
        if (mounted) {
          setState(() {
            _processingAdoptions.remove(adoption.adoptionId);
          });
        }
      }
    }
  }

  Future<void> _rejectAdoption(BuildContext context, Adoption adoption) async {
    final adoptionController = context.read<AdoptionController>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Adoption'),
        content: const Text('Are you sure you want to reject this adoption request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _processingAdoptions[adoption.adoptionId] = true;
      });

      try {
        final success = await adoptionController.updateAdoptionStatus(
          adoption.adoptionId,
          'rejected',
          notes: 'Adoption request rejected by shelter',
        );

        if (success) {
          _showSuccessMessage('Adoption request rejected');
        } else {
          _showErrorMessage(adoptionController.error);
        }
      } catch (e) {
        _showErrorMessage('Failed to reject adoption: $e');
      } finally {
        if (mounted) {
          setState(() {
            _processingAdoptions.remove(adoption.adoptionId);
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

  Future<ShelterPetModel?> _getPetDetails(String petId) async {
    try {
      final doc = await _petService.getPetById(petId);
      return doc;
    } catch (e) {
      return null;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}