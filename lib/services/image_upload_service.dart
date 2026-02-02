// services/image_upload_service.dart
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageUploadService {
  final SupabaseClient _supabaseClient;

  ImageUploadService() : _supabaseClient = Supabase.instance.client;

  // Upload image to Supabase Storage
  Future<String> uploadImage({
    required File imageFile,
    required String bucketName,
    required String filePath,
    String? fileName,
  }) async {
    try {
      // Generate unique filename if not provided
      final uniqueFileName = fileName ?? '${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      final fullPath = '$filePath/$uniqueFileName';

      // Upload the file
      await _supabaseClient.storage
          .from(bucketName)
          .upload(fullPath, imageFile);

      // Get public URL
      final String publicUrl = _supabaseClient.storage
          .from(bucketName)
          .getPublicUrl(fullPath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Upload multiple images
  Future<List<String>> uploadMultipleImages({
    required List<File> imageFiles,
    required String bucketName,
    required String filePath,
  }) async {
    try {
      final List<String> urls = [];

      for (final imageFile in imageFiles) {
        final url = await uploadImage(
          imageFile: imageFile,
          bucketName: bucketName,
          filePath: filePath,
        );
        urls.add(url);
      }

      return urls;
    } catch (e) {
      throw Exception('Failed to upload multiple images: $e');
    }
  }

  // Delete image from Supabase Storage
  Future<void> deleteImage({
    required String bucketName,
    required String filePath,
  }) async {
    try {
      await _supabaseClient.storage
          .from(bucketName)
          .remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  // Update image (delete old and upload new)
  Future<String> updateImage({
    required File newImageFile,
    required String bucketName,
    required String newFilePath,
    required String? oldFilePath, // Can be null if no previous image
    String? fileName,
  }) async {
    try {
      // Delete old image if exists
      if (oldFilePath != null && oldFilePath.isNotEmpty) {
        await deleteImage(
          bucketName: bucketName,
          filePath: oldFilePath,
        );
      }

      // Upload new image
      return await uploadImage(
        imageFile: newImageFile,
        bucketName: bucketName,
        filePath: newFilePath,
        fileName: fileName,
      );
    } catch (e) {
      throw Exception('Failed to update image: $e');
    }
  }

  // Get image URL from storage path
  String getImageUrl({
    required String bucketName,
    required String filePath,
  }) {
    return _supabaseClient.storage
        .from(bucketName)
        .getPublicUrl(filePath);
  }

  // Check if file exists in storage
  Future<bool> imageExists({
    required String bucketName,
    required String filePath,
  }) async {
    try {
      final response = await _supabaseClient.storage
          .from(bucketName)
          .list(path: filePath);

      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}