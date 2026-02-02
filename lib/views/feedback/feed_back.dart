// views/feedback_page.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:pawfect_care/models/feedback_model.dart';
import 'package:pawfect_care/services/feedback_service.dart';

class FeedbackPage extends StatefulWidget {
  final String userId;
  final String userName;
  final String userEmail;

  const FeedbackPage({
    super.key,
    required this.userId,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackService = FeedbackService();
  final TextEditingController _messageController = TextEditingController();

  String _selectedType = 'suggestion';
  int _selectedRating = 5;
  bool _isLoading = false;
  bool _isSubmitted = false;

  final List<Map<String, dynamic>> _feedbackTypes = [
    {'value': 'suggestion', 'label': 'Suggestion', 'icon': Iconsax.lamp_on},
    {'value': 'bug', 'label': 'Bug Report', 'icon': Iconsax.cloud_cross},
    {'value': 'complaint', 'label': 'Complaint', 'icon': Iconsax.info_circle},
    {'value': 'compliment', 'label': 'Compliment', 'icon': Iconsax.heart},
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final feedback = FeedbackModel(
        id: '',
        userId: widget.userId,
        userName: widget.userName,
        email: widget.userEmail,
        type: _selectedType,
        message: _messageController.text,
        rating: _selectedRating,
        createdAt: DateTime.now(),
      );

      await _feedbackService.submitFeedback(feedback);
      
      setState(() => _isSubmitted = true);
      _messageController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Feedback submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit feedback: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback & Reviews'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isSubmitted)
              _buildSuccessMessage(),
            if (!_isSubmitted)
              _buildFeedbackForm(),
            const SizedBox(height: 32),
            _buildRatingGuide(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Iconsax.tick_circle,
            size: 64,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Thank You for Your Feedback!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your feedback helps us improve Pawfect Care for everyone. '
            'We appreciate you taking the time to share your thoughts.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() => _isSubmitted = false),
            child: const Text('Submit More Feedback'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share Your Feedback',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Help us improve by sharing your experience with Pawfect Care',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 24),
          
          // Feedback Type Selection
          Text(
            'Feedback Type',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _feedbackTypes.map((type) {
              final isSelected = _selectedType == type['value'];
              return ChoiceChip(
                label: Text(type['label']),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedType = type['value']);
                },
                avatar: Icon(type['icon'], size: 18),
                selectedColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          
          // Rating
          Text(
            'Overall Rating',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _selectedRating ? Iconsax.star1 : Iconsax.star,
                  color: AppTheme.secondaryColor,
                  size: 32,
                ),
                onPressed: () {
                  setState(() => _selectedRating = index + 1);
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          Text(
            _getRatingText(_selectedRating),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 24),
          
          // Message
          TextFormField(
            controller: _messageController,
            decoration: InputDecoration(
              labelText: 'Your Feedback',
               border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
              alignLabelWithHint: true,
            ),
            maxLines: 5,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please share your feedback';
              }
              if (value.length < 10) {
                return 'Please provide more details (at least 10 characters)';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          
          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitFeedback,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Submit Feedback'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingGuide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rating Guide',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        _buildRatingGuideItem(1, 'Poor - Significant issues need attention'),
        _buildRatingGuideItem(2, 'Fair - Some problems need improvement'),
        _buildRatingGuideItem(3, 'Good - Average experience, room for growth'),
        _buildRatingGuideItem(4, 'Very Good - Great experience with minor issues'),
        _buildRatingGuideItem(5, 'Excellent - Outstanding experience overall'),
      ],
    );
  }

  Widget _buildRatingGuideItem(int rating, String description) {
    return ListTile(
      leading: Icon(
        Iconsax.star1,
        color: AppTheme.secondaryColor,
        size: 20,
      ),
      title: Text('$rating Star: $description'),
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Poor - We\'re sorry to hear about your experience';
      case 2:
        return 'Fair - We\'ll work to improve';
      case 3:
        return 'Good - Thanks for your feedback';
      case 4:
        return 'Very Good - We\'re glad you enjoyed it';
      case 5:
        return 'Excellent - Thank you for the perfect rating!';
      default:
        return '';
    }
  }
}