// views/shelter/success_stories/add_edit_story.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/success_story_controller.dart';
import 'package:pawfect_care/models/success_story_model.dart';
import 'package:iconsax/iconsax.dart';

class AddEditStoryScreen extends StatefulWidget {
  final String shelterId;
  final SuccessStory? story;

  const AddEditStoryScreen({
    super.key,
    required this.shelterId,
    this.story,
  });

  @override
  State<AddEditStoryScreen> createState() => _AddEditStoryScreenState();
}

class _AddEditStoryScreenState extends State<AddEditStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.story != null) {
      _titleController.text = widget.story!.title;
      _descriptionController.text = widget.story!.description;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storyController = context.watch<SuccessStoryController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story == null ? 'Add Success Story' : 'Edit Story'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.camera),
            onPressed: () => storyController.pickImage(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Image Preview
              _buildImageSection(storyController),
              const SizedBox(height: 24),

              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Story Title*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Iconsax.text),
                ),
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Story Description*',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                maxLength: 1000,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  if (value.length < 10) {
                    return 'Description should be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Error Message
              if (storyController.error.isNotEmpty)
                Text(
                  storyController.error,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 16),

              // Submit Button
              ElevatedButton(
                onPressed: storyController.isLoading ? null : _submitForm,
                child: storyController.isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.story == null ? 'Add Story' : 'Update Story'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(SuccessStoryController controller) {
    final hasSelectedImage = controller.selectedImage != null;
    final hasExistingImage = widget.story?.imageUrl?.isNotEmpty ?? false;

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.grey.shade100,
          ),
          child: hasSelectedImage
              ? Image.file(
                  File(controller.selectedImage!.path),
                  fit: BoxFit.cover,
                )
              : hasExistingImage
                  ? Image.network(
                      widget.story!.imageUrl,
                      fit: BoxFit.cover,
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.gallery, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Add a photo to your story'),
                        ],
                      ),
                    ),
        ),
        const SizedBox(height: 8),
        if (hasSelectedImage || hasExistingImage)
          TextButton(
            onPressed: () {
              if (hasSelectedImage) {
                controller.removeSelectedImage();
              }
            },
            child: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
          ),
      ],
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final storyController = context.read<SuccessStoryController>();
    final success = widget.story == null
        ? await storyController.createSuccessStory(
            shelterId: widget.shelterId,
            title: _titleController.text,
            description: _descriptionController.text,
          )
        : await storyController.updateSuccessStory(
            story: widget.story!,
            title: _titleController.text,
            description: _descriptionController.text,
          );

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.story == null 
              ? 'Story added successfully!' 
              : 'Story updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}