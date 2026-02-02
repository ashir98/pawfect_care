// views/pet_owner/vet/vet_profile_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/models/availability_model.dart';
import 'package:pawfect_care/views/pet_owner/pet/edit_pet.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/controllers/availability_controller.dart';
import 'package:pawfect_care/models/pet_model.dart';
import 'package:pawfect_care/models/appointment_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class VetProfileScreen extends StatefulWidget {
  final UserModel veterinarian;

  const VetProfileScreen({super.key, required this.veterinarian});

  @override
  State<VetProfileScreen> createState() => _VetProfileScreenState();
}

class _VetProfileScreenState extends State<VetProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPetId;
  String _reason = '';
  String? _selectedSlotId;
  AvailabilitySlot? _selectedSlot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserPets();
      _loadAvailableSlots();
      _setupAvailabilityListener();
    });
  }

  void _loadUserPets() {
    final petController = Provider.of<PetController>(context, listen: false);
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    petController.loadPets(currentUserId);
  }

  void _loadAvailableSlots() {
    final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
    availabilityController.getAllVeterinarianSlots(widget.veterinarian.id);
  }

  void _setupAvailabilityListener() {
    final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
    availabilityController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appointmentController = Provider.of<AppointmentController>(context);
    final petController = Provider.of<PetController>(context);
    final availabilityController = Provider.of<AvailabilityController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.veterinarian.name,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Iconsax.refresh),
            onPressed: () {
              _loadAvailableSlots();
              final appointmentController = Provider.of<AppointmentController>(context, listen: false);
              appointmentController.loadVeterinarianAppointments(widget.veterinarian.id);
            },
          ),
        ],
      ),
      body: _buildBody(context, petController, appointmentController, availabilityController),
    );
  }

  Widget _buildBody(BuildContext context, PetController petController, 
      AppointmentController appointmentController, AvailabilityController availabilityController) {
    
    if (petController.isLoading || availabilityController.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Loading information...',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    if (petController.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Error loading pets',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              petController.error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadUserPets,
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

    if (availabilityController.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Error loading availability',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              availabilityController.error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadAvailableSlots,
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

    if (petController.pets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.pet, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'No pets found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please add a pet before booking an appointment',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                goTo(context, AddEditPetScreen(ownerId: FirebaseAuth.instance.currentUser!.uid));
              },
              icon: Icon(Iconsax.add, size: 18),
              label: Text('Add a Pet'),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vet Profile Header
          _buildVetProfileHeader(),
          const SizedBox(height: 24),

          // Vet Information
          _buildVetInformation(),
          const SizedBox(height: 24),

          // Book Appointment Section
          _buildAppointmentSection(context, petController, appointmentController, availabilityController),
        ],
      ),
    );
  }

  Widget _buildVetProfileHeader() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.4) , width: 3),
            ),
            child: ClipOval(
              child: widget.veterinarian.photoUrl != null && widget.veterinarian.photoUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: widget.veterinarian.photoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Center(
                        child: Icon(
                          Iconsax.user,
                          size: 40,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Iconsax.user,
                        size: 40,
                        color: AppTheme.primaryColor,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.veterinarian.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Veterinarian',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVetInformation() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Iconsax.profile_2user, size: 20, color: Theme.of(context).primaryColor),
                SizedBox(width: 8),
                Text(
                  'Contact Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Iconsax.sms, 'Email', widget.veterinarian.email),
            if (widget.veterinarian.phone != null)
              _buildInfoRow(Iconsax.call, 'Phone', widget.veterinarian.phone!),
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
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentSection(BuildContext context, PetController petController, 
      AppointmentController appointmentController, AvailabilityController availabilityController) {
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Iconsax.calendar, size: 20, color: Theme.of(context).primaryColor),
                  SizedBox(width: 8),
                  Text(
                    'Book Appointment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pet Selection
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Select Pet',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.pet),
                ),
                initialValue: _selectedPetId,
                items: petController.pets.map((Pet pet) {
                  return DropdownMenuItem<String>(
                    value: pet.petId,
                    child: Text(pet.name),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a pet';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    _selectedPetId = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Available Time Slots
              _buildAvailableSlotsByDate(availabilityController),
              const SizedBox(height: 16),

              // Reason for Visit
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Reason for Visit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Iconsax.document),
                  hintText: 'e.g., Vaccination, Check-up, Emergency',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter reason for visit';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    _reason = value;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Book Appointment Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() && _selectedSlot != null) {
                      final availabilityController = Provider.of<AvailabilityController>(context, listen: false);
                      final slot = await availabilityController.getSlotById(_selectedSlot!.slotId);
                      
                      if (slot == null || !slot.isAvailable) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('This time slot is no longer available. Please choose another time.'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        availabilityController.getAllVeterinarianSlots(widget.veterinarian.id);
                        return;
                      }

                      final selectedPet = petController.pets.firstWhere(
                        (pet) => pet.petId == _selectedPetId,
                      );

                      final newAppointment = Appointment(
                        appointmentId: '',
                        petId: selectedPet.petId,
                        veterinarianId: widget.veterinarian.id,
                        ownerId: FirebaseAuth.instance.currentUser!.uid,
                        slotId: _selectedSlot!.slotId,
                        dateTime: _selectedSlot!.startDateTime,
                        reason: _reason,
                        status: 'requested',
                        notes: null,
                        createdAt: DateTime.now(),
                        updatedAt: null,
                      );

                      final success = await appointmentController.createAppointment(
                        newAppointment, 
                        _selectedSlot!.slotId
                      );

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Appointment requested successfully! Waiting for vet confirmation.'),
                            backgroundColor: Colors.green,
                          ),
                        );

                        _formKey.currentState!.reset();
                        setState(() {
                          _selectedPetId = null;
                          _selectedSlotId = null;
                          _selectedSlot = null;
                          _reason = '';
                        });
                        
                        availabilityController.getAllVeterinarianSlots(widget.veterinarian.id);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to book appointment: ${appointmentController.error}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } else if (_selectedSlot == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please select an available time slot'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                  icon: Icon(Iconsax.calendar_add, size: 18),
                  label: appointmentController.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text('Request Appointment'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailableSlotsByDate(AvailabilityController controller) {
    final availableSlots = controller.availableSlots.where((slot) => slot.isAvailable).toList();
    
    if (availableSlots.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Time Slots',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text(
            'No available slots at the moment. Please check back later.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      );
    }

    final Map<String, List<AvailabilitySlot>> slotsByDate = {};
    for (final slot in availableSlots) {
      final dateKey = DateFormat('MMM dd, yyyy').format(slot.date);
      if (!slotsByDate.containsKey(dateKey)) {
        slotsByDate[dateKey] = [];
      }
      slotsByDate[dateKey]!.add(slot);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Time Slots',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        ...slotsByDate.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.secondaryColor,
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entry.value.map((slot) {
                  final isActuallyAvailable = slot.isAvailable && 
                      !_hasAppointmentForSlot(slot.slotId);
                  
                  return ChoiceChip(
                    label: Text(
                      slot.startTime.format(context),
                      style: TextStyle(
                        color: _selectedSlotId == slot.slotId ? Colors.white : 
                            isActuallyAvailable ? null : Colors.grey,
                      ),
                    ),
                    selected: _selectedSlotId == slot.slotId,
                    selectedColor: AppTheme.secondaryColor,
                    backgroundColor: isActuallyAvailable ? Colors.grey.shade100 : Colors.grey.shade200,
                    onSelected: isActuallyAvailable 
                        ? (selected) {
                            setState(() {
                              _selectedSlotId = selected ? slot.slotId : null;
                              _selectedSlot = selected ? slot : null;
                            });
                          }
                        : null,
                  );
                }).toList(),
              ),
              SizedBox(height: 16),
            ],
          );
        }),
      ],
    );
  }

  bool _hasAppointmentForSlot(String slotId) {
    final appointmentController = Provider.of<AppointmentController>(context, listen: false);
    return appointmentController.appointments.any((appt) => 
        appt.slotId == slotId && 
        (appt.status == 'confirmed' || appt.status == 'requested'));
  }
}