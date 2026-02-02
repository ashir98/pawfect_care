// controllers/user_controller.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/services/image_upload_service.dart';
import 'package:pawfect_care/services/user_service.dart';

class UserController with ChangeNotifier {
  final UserService _userService = UserService();

  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _imagePicker = ImagePicker();
  
  // State variables
  List<UserModel> _veterinarians = [];
  bool _isLoading = false;
  String _error = '';
  UserModel? _currentUser;
  XFile? _selectedImage;
  List<UserModel> _shelters = [];
List<UserModel> get shelters => _shelters;
List<UserModel> _shelterVolunteers = [];
  List<UserModel> get shelterVolunteers => _shelterVolunteers;

  // Getters
  List<UserModel> get veterinarians => _veterinarians;
  bool get isLoading => _isLoading;
  String get error => _error;
  UserModel? get currentUser => _currentUser;
  XFile? get selectedImage => _selectedImage;

  // Load all veterinarians
  Future<void> loadAllVeterinarians() async {
    _setLoading(true);
    _error = '';

    try {
      _veterinarians = await _userService.getAllVeterinarians();
      _error = '';
    } catch (e) {
      _error = 'Failed to load veterinarians: $e';
      _veterinarians = [];
    } finally {
      _setLoading(false);
    }
  }

  // Load popular veterinarians
  Future<void> loadPopularVeterinarians({int limit = 4}) async {
    _setLoading(true);
    _error = '';

    try {
      _veterinarians = await _userService.getPopularVeterinarians(limit: limit);
      _error = '';
    } catch (e) {
      _error = 'Failed to load veterinarians: $e';
      _veterinarians = [];
    } finally {
      _setLoading(false);
    }
  }



  // controllers/user_controller.dart - Add these methods
// Load veterinarian data
Future<void> loadVeterinarianData(String vetId) async {
  try {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _userService.getVeterinarianById(vetId);
    _error = '';
  } catch (e) {
    _error = 'Failed to load veterinarian data: $e';
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
Future<void> loadShelters() async {
  try {
    // You'll need to add this method to UserService
    _shelters = await _userService.getAllShelters();
    _error = '';
  } catch (e) {
    _error = 'Failed to load shelters: $e';
    _shelters = [];
  }
  notifyListeners();
}

// Update veterinarian profile
Future<bool> updateVeterinarianProfile({
  required String name,
  required String phone,
  String? photoUrl,
}) async {
  if (_currentUser == null) return false;

  try {
    _isLoading = true;
    notifyListeners();

    final updates = {
      'name': name,
      'phone': phone,
      if (photoUrl != null) 'photoUrl': photoUrl,
    };

    await _userService.updateVeterinarianProfile(_currentUser!.id, updates);

    // Update local user data
    _currentUser = UserModel(
      id: _currentUser!.id,
      name: name,
      email: _currentUser!.email,
      phone: phone,
      photoUrl: photoUrl ?? _currentUser!.photoUrl,
      role: _currentUser!.role,
      createdAt: _currentUser!.createdAt,
    );

    _error = '';
    return true;
  } catch (e) {
    _error = 'Failed to update veterinarian profile: $e';
    return false;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}





   Future<void> loadUserData(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentUser = await _userService.getUserById(userId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load user data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  

  // Select image from gallery
  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );

      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to pick image: $e';
      notifyListeners();
    }
  }

  // Remove selected image
  void removeSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Upload profile image
  Future<String?> uploadProfileImage() async {
    if (_selectedImage == null || _currentUser == null) return null;

    try {
      _isLoading = true;
      notifyListeners();

      final file = File(_selectedImage!.path);
      final imageUrl = await _imageUploadService.uploadImage(
        imageFile: file,
        bucketName: 'user-profiles',
        filePath: 'users/${_currentUser!.id}',
        fileName: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      return imageUrl;
    } catch (e) {
      _error = 'Failed to upload image: $e';
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    required String name,
    required String phone,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final updates = {
        'name': name,
        'phone': phone,
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

      await _userService.updateUserProfile(_currentUser!.id, updates);

      // Update local user data
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: name,
        email: _currentUser!.email,
        phone: phone,
        photoUrl: photoUrl ?? _currentUser!.photoUrl,
        role: _currentUser!.role,
        createdAt: _currentUser!.createdAt,
      );

      _error = '';
      return true;
    } catch (e) {
      _error = 'Failed to update profile: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  // Add to UserController
Future<void> refreshUserData(String userId) async {
  await loadUserData(userId);
}



Future<void> loadVolunteerShelters(List<String> shelterIds) async {
    if (shelterIds.isEmpty) {
      _shelterVolunteers = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      _shelterVolunteers = await _userService.getSheltersByIds(shelterIds);
      _error = '';
    } catch (e) {
      _error = 'Failed to load volunteer shelters: $e';
      _shelterVolunteers = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream version for real-time updates
  Stream<List<UserModel>> getVolunteerSheltersStream(List<String> shelterIds) {
    return _userService.getSheltersByIdsStream(shelterIds);
  }


  void clearUserData() {
    _currentUser = null;
    _selectedImage = null;
    _shelterVolunteers = [];
    _shelters = [];
    _veterinarians = [];
    _error = '';
    notifyListeners();
  }

  

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}