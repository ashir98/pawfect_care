// views/shelter/contact_forms.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/models/contact_form.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/form_controller.dart';
import 'package:pawfect_care/controllers/user_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:iconsax/iconsax.dart';

class ShelterContactFormsScreen extends StatelessWidget {
  const ShelterContactFormsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(

        title: const Text('Contact Shelters'),
        elevation: 0,
      ),
      body: _buildFormOptions(context),
    );
  }

  Widget _buildFormOptions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose how you\'d like to help:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.onBackgroundColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // Form Option Cards
          Expanded(
            child: ListView(
              children: [
                _buildFormOptionCard(
                  icon: Iconsax.message,
                  title: 'Send Inquiry',
                  description: 'Ask questions about shelter services, adoption process, or general information',
                  color: AppTheme.secondaryColor,
                  onTap: () => _navigateToForm(context, FormType.inquiry),
                ),
                const SizedBox(height: 12),
                _buildFormOptionCard(
                  icon: Iconsax.activity,
                  title: 'Become Volunteer',
                  description: 'Apply to volunteer and help animals in need at the shelter',
                 color: AppTheme.secondaryColor,
                  onTap: () => _navigateToForm(context, FormType.volunteer),
                ),
                const SizedBox(height: 12),
                _buildFormOptionCard(
                  icon: Iconsax.heart,
                  title: 'Make Donation',
                  description: 'Support shelters with financial donations or supply contributions',
                  color: AppTheme.secondaryColor,
                  onTap: () => _navigateToForm(context, FormType.donation),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormOptionCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppTheme.primaryColor.withOpacity(0.1),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.onBackgroundColor,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
        trailing: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Iconsax.arrow_right_3,
            color: AppTheme.primaryColor,
            size: 18,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  void _navigateToForm(BuildContext context, FormType formType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContactFormScreen(formType: formType),
      ),
    );
  }
}

class ContactFormScreen extends StatefulWidget {
  final FormType formType;

  const ContactFormScreen({super.key, required this.formType});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late FormController _formController;
  
  // Form fields
  String _selectedShelterId = '';
  String _userName = '';
  String _userEmail = '';
  String _userPhone = '';
  String _subject = '';
  String _message = '';
  
  // Additional fields for specific forms
  String _availability = '';
  String _experience = '';
  String _donationType = '';
  String _donationAmount = '';

  bool _isInitialized = false;
  bool _isUserDataLoaded = false;

  @override
  void initState() {
    super.initState();
    _formController = FormController();
    _loadSheltersAndUserData();
  }

  Future<void> _loadSheltersAndUserData() async {
    final userController = context.read<UserController>();
    final authController = context.read<AuthController>();
    
    // Load shelters
    await userController.loadShelters();
    
    // Get current user data from AuthController
    final currentUser = authController.getUser;
    if (currentUser != null) {
      setState(() {
        _userName = currentUser.name;
        _userEmail = currentUser.email;
        _userPhone = currentUser.phone ?? '';
        _isUserDataLoaded = true;
      });
    }
    
    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();
    final authController = context.watch<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(

        title: Text(_getFormTitle()),
        elevation: 0,
      ),
      body: !_isInitialized || userController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : userController.shelters.isEmpty
              ? const Center(
                  child: Text(
                    'No shelters available at the moment',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        // Shelter Selection
                        _buildShelterDropdown(userController.shelters),
                        const SizedBox(height: 20),
                        
                        // User Information
                        _buildUserInfoSection(authController.getUser),
                        const SizedBox(height: 20),
                        
                        // Form Specific Fields
                        _buildFormSpecificFields(),
                        const SizedBox(height: 20),
                        
                        // Message
                        _buildMessageField(),
                        const SizedBox(height: 30),
                        
                        // Submit Button
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildShelterDropdown(List<UserModel> shelters) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Shelter *',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.onBackgroundColor,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedShelterId.isNotEmpty ? _selectedShelterId : null,
          items: shelters.map((shelter) {
            return DropdownMenuItem(
              value: shelter.id,
              child: Text(
                shelter.name,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedShelterId = value!;
            });
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            hintText: 'Choose a shelter',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a shelter';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildUserInfoSection(UserModel? currentUser) {
    // Use the current user data if available, otherwise use the form fields
    final displayName = currentUser?.name ?? _userName;
    final displayEmail = currentUser?.email ?? _userEmail;
    final displayPhone = currentUser?.phone ?? _userPhone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Information',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.onBackgroundColor,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: displayName,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
          onChanged: (value) => _userName = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: displayEmail,
          decoration: const InputDecoration(
            labelText: 'Email *',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
          onChanged: (value) => _userEmail = value,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: displayPhone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) => _userPhone = value,
        ),
      ],
    );
  }

  Widget _buildFormSpecificFields() {
    switch (widget.formType) {
      case FormType.volunteer:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Volunteer Information',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.onBackgroundColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Availability (Days/Times)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) => _availability = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Experience with Animals',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) => _experience = value,
            ),
          ],
        );
      
      case FormType.donation:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Donation Information',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.onBackgroundColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Donation Type (Money, Supplies, Food, etc.)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) => _donationType = value,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Donation Amount/Items',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) => _donationAmount = value,
            ),
          ],
        );
      
      case FormType.inquiry:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inquiry Details',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.onBackgroundColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Subject *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a subject';
                }
                return null;
              },
              onChanged: (value) => _subject = value,
            ),
          ],
        );
    }
  }

  Widget _buildMessageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getMessageLabel(),
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.onBackgroundColor,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          maxLines: 5,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your message';
            }
            return null;
          },
          onChanged: (value) => _message = value,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: AppTheme.onPrimaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Submit Form',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _getFormTitle() {
    switch (widget.formType) {
      case FormType.inquiry:
        return 'Send Inquiry';
      case FormType.volunteer:
        return 'Volunteer Application';
      case FormType.donation:
        return 'Donation Interest';
      default:
        return 'Contact Form';
    }
  }

  String _getMessageLabel() {
    switch (widget.formType) {
      case FormType.inquiry:
        return 'Your Inquiry *';
      case FormType.volunteer:
        return 'Why do you want to volunteer? *';
      case FormType.donation:
        return 'Additional donation details *';
      default:
        return 'Message *';
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Get the final values (use current user data if available, otherwise use form inputs)
    final authController = context.read<AuthController>();
    final currentUser = authController.getUser;
    
    final finalUserName = currentUser?.name ?? _userName;
    final finalUserEmail = currentUser?.email ?? _userEmail;
    final finalUserPhone = currentUser?.phone ?? _userPhone;

    // Build the message with additional form data
    String fullMessage = _message;
    
    if (widget.formType == FormType.volunteer) {
      fullMessage += '\n\nVolunteer Details:';
      if (_availability.isNotEmpty) fullMessage += '\nAvailability: $_availability';
      if (_experience.isNotEmpty) fullMessage += '\nExperience: $_experience';
    } else if (widget.formType == FormType.donation) {
      fullMessage += '\n\nDonation Details:';
      if (_donationType.isNotEmpty) fullMessage += '\nType: $_donationType';
      if (_donationAmount.isNotEmpty) fullMessage += '\nAmount/Items: $_donationAmount';
    }

    showLoading(context);

    final success = await _formController.submitContactForm(
      shelterId: _selectedShelterId,
      userName: finalUserName,
      userEmail: finalUserEmail,
      userPhone: finalUserPhone,
      formType: widget.formType,
      subject: _subject.isNotEmpty ? _subject : _getFormTitle(),
      message: fullMessage,
    );

    hideLoading(context);

    if (success) {
      showMessage(context, 'Form submitted successfully!');
      Navigator.pop(context);
    } else {
      showMessage(
        context,
        _formController.getErrorMessage ?? 'Failed to submit form',
        isError: true,
      );
    }
  }
}