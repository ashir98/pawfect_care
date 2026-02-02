import 'package:flutter/material.dart';
import 'package:pawfect_care/views/shelter/adoptable_pets/add_pet.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/shelter_pet_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/models/shelter_pet_model.dart';
import 'package:pawfect_care/helper/helper.dart';

class ShelterPetsListScreen extends StatelessWidget {
  const ShelterPetsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);
    var petController = Provider.of<ShelterPetController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Pets for Adoption"),
      ),
      body: StreamBuilder<List<ShelterPetModel>>(
        stream: petController.getAvailablePetsByShelter(authController.getUser!.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final pets = snapshot.data ?? [];

          if (pets.isEmpty) {
            return const Center(
              child: Text(
                'No pets listed for adoption yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return _buildPetCard(context, pet, petController);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddPetFormScreen(
                shelterId: authController.getUser!.id,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPetCard(BuildContext context, ShelterPetModel pet, ShelterPetController petController) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: pet.photoUrl != null
            ? CircleAvatar(
                backgroundImage: NetworkImage(pet.photoUrl!),
                radius: 25,
              )
            : const CircleAvatar(
                child: Icon(Icons.pets),
                radius: 25,
              ),
        title: Text(
          pet.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${pet.species} - ${pet.breed}'),
            Text('Age: ${pet.age} years, ${pet.gender}'),
            Text('Health: ${pet.healthStatus}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuSelection(context, value, pet, petController),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'adopted', child: Text('Mark as Adopted')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  void _handleMenuSelection(BuildContext context, String value, ShelterPetModel pet, ShelterPetController petController) {
    switch (value) {
      case 'edit':
        _showEditDialog(context, pet, petController);
        break;
      case 'adopted':
        _markAsAdopted(context, pet, petController);
        break;
      case 'delete':
        _deletePet(context, pet, petController);
        break;
    }
  }

  void _showEditDialog(BuildContext context, ShelterPetModel pet, ShelterPetController petController) {
    // Implement edit dialog similar to AddPetFormScreen but with pre-filled data
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Pet Details'),
        content: const Text('Edit functionality to be implemented'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Implement edit logic
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _markAsAdopted(BuildContext context, ShelterPetModel pet, ShelterPetController petController) async {
    showLoading(context);
    final success = await petController.markAsAdopted(pet.petId);
    hideLoading(context);

    if (success) {
      showMessage(context, 'Pet marked as adopted successfully!');
    } else {
      showMessage(
        context,
        petController.getErrorMessage ?? 'Failed to mark as adopted',
        isError: true,
      );
    }
  }

  void _deletePet(BuildContext context, ShelterPetModel pet, ShelterPetController petController) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this pet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      showLoading(context);
      final success = await petController.deletePet(pet.petId);
      hideLoading(context);

      if (success) {
        showMessage(context, 'Pet deleted successfully!');
      } else {
        showMessage(
          context,
          petController.getErrorMessage ?? 'Failed to delete pet',
          isError: true,
        );
      }
    }
  }
}