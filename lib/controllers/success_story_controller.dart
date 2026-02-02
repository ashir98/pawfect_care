// controllers/success_story_controller.dart
import 'package:flutter/foundation.dart';
import 'package:pawfect_care/models/success_story_model.dart';
import 'package:pawfect_care/services/success_story_service.dart';
import 'package:pawfect_care/services/image_upload_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class SuccessStoryController with ChangeNotifier {
  final SuccessStoryService _storyService = SuccessStoryService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _imagePicker = ImagePicker();

  // State variables
  List<SuccessStory> _stories = [];
  bool _isLoading = false;
  String _error = '';
  XFile? _selectedImage;

  // Getters
  List<SuccessStory> get stories => _stories;
  bool get isLoading => _isLoading;
  String get error => _error;
  XFile? get selectedImage => _selectedImage;

  // Load success stories for a shelter
  Future<void> loadStoriesByShelter(String shelterId) async {
    _setLoading(true);
    _error = '';

    try {
      _stories = await _storyService.getStoriesByShelter(shelterId);
      _error = '';
    } catch (e) {
      _error = 'Failed to load success stories: $e';
      _stories = [];
    } finally {
      _setLoading(false);
    }
  }

  // Stream of success stories for real-time updates
  Stream<List<SuccessStory>> streamStoriesByShelter(String shelterId) {
    return _storyService.streamStoriesByShelter(shelterId);
  }

  // Pick image from gallery
  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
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

  // Upload story image
  Future<String?> uploadStoryImage(String storyId) async {
    if (_selectedImage == null) return null;

    try {
      final file = File(_selectedImage!.path);
      final imageUrl = await _imageUploadService.uploadImage(
        imageFile: file,
        bucketName: 'success-stories',
        filePath: 'stories/$storyId',
        fileName: '${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      return imageUrl;
    } catch (e) {
      _error = 'Failed to upload image: $e';
      notifyListeners();
      return null;
    }
  }

  // Create a new success story
  Future<bool> createSuccessStory({
    required String shelterId,
    required String title,
    required String description,
  }) async {
    _setLoading(true);
    _error = '';

    try {
      final storyId = DateTime.now().millisecondsSinceEpoch.toString();
      String? imageUrl;

      // Upload image if selected
      if (_selectedImage != null) {
        final uploadedUrl = await uploadStoryImage(storyId);
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      final story = SuccessStory(
        storyId: storyId,
        shelterId: shelterId,
        title: title,
        description: description,
        imageUrl: imageUrl ?? '',
        createdAt: DateTime.now(),
      );

      await _storyService.createSuccessStory(story);
      
      // Add to local list
      _stories.insert(0, story);
      
      // Clear selected image
      _selectedImage = null;
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create success story: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }


  // controllers/success_story_controller.dart - Add this method
// Load all success stories (not just by shelter)
Future<void> loadStories({int limit = 10}) async {
  _setLoading(true);
  _error = '';

  try {
    // You'll need to create a method in your service to get all stories
    // For now, let's modify the existing method or create a new one

    _stories = await _storyService.getAllStories();
    _error = '';
  } catch (e) {
    _error = 'Failed to load success stories: $e';
    _stories = [];
  } finally {
    _setLoading(false);
  }
}

  // Update a success story
  Future<bool> updateSuccessStory({
    required SuccessStory story,
    String? title,
    String? description,
  }) async {
    _setLoading(true);
    _error = '';

    try {
      String? imageUrl = story.imageUrl;
      
      // Upload new image if selected
      if (_selectedImage != null) {
        final uploadedUrl = await uploadStoryImage(story.storyId);
        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      final updatedStory = story.copyWith(
        title: title ?? story.title,
        description: description ?? story.description,
        imageUrl: imageUrl ?? story.imageUrl,
        updatedAt: DateTime.now(),
      );

      await _storyService.updateSuccessStory(updatedStory);
      
      // Update local list
      final index = _stories.indexWhere((s) => s.storyId == story.storyId);
      if (index != -1) {
        _stories[index] = updatedStory;
      }
      
      // Clear selected image
      _selectedImage = null;
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update success story: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete a success story
  Future<bool> deleteSuccessStory(String storyId) async {
    _setLoading(true);
    _error = '';

    try {
      await _storyService.deleteSuccessStory(storyId);
      
      // Remove from local list
      _stories.removeWhere((story) => story.storyId == storyId);
      
      _error = '';
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete success story: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Clear error
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // Helper method to set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}