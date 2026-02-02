// views/shelter/success_stories/success_stories_list.dart
import 'package:flutter/material.dart';
import 'package:pawfect_care/views/shelter/success_story/add_edit_success_story.dart';
import 'package:provider/provider.dart';
import 'package:pawfect_care/controllers/success_story_controller.dart';
import 'package:pawfect_care/models/success_story_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pawfect_care/core/theme.dart';
import 'package:intl/intl.dart';

class SuccessStoriesListScreen extends StatefulWidget {
  final String shelterId;

  const SuccessStoriesListScreen({super.key, required this.shelterId});

  @override
  State<SuccessStoriesListScreen> createState() =>
      _SuccessStoriesListScreenState();
}

class _SuccessStoriesListScreenState extends State<SuccessStoriesListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<SuccessStoryController>()
          .loadStoriesByShelter(widget.shelterId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final storyController = context.watch<SuccessStoryController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Success Stories',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: Icon(Iconsax.add, color: AppTheme.onPrimaryColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditStoryScreen(
                    shelterId: widget.shelterId,
                  ),
                ),
              ).then((_) {
                // Reload when returning
                context
                    .read<SuccessStoryController>()
                    .loadStoriesByShelter(widget.shelterId);
              });
            },
          ),
        ],
      ),
      body: _buildBody(storyController),
    );
  }

  Widget _buildBody(SuccessStoryController controller) {
    if (controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            SizedBox(height: 16),
            Text(
              'Loading success stories...',
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 48, color: AppTheme.errorColor),
            SizedBox(height: 16),
            Text(
              'Error loading stories',
              style: TextStyle(
                color: AppTheme.errorColor,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              controller.error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.onBackgroundColor.withOpacity(0.6),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                await controller.loadStoriesByShelter(widget.shelterId);
              },
              icon: Icon(Iconsax.refresh, size: 18),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (controller.stories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.heart, size: 64, color: Colors.grey.shade400),
            SizedBox(height: 16),
            Text(
              'No success stories yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackgroundColor.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Share your adoption success stories to inspire others',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.onBackgroundColor.withOpacity(0.5),
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditStoryScreen(
                      shelterId: widget.shelterId,
                    ),
                  ),
                ).then((_) {
                  context
                      .read<SuccessStoryController>()
                      .loadStoriesByShelter(widget.shelterId);
                });
              },
              icon: Icon(Iconsax.add, size: 18),
              label: Text('Add First Story'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.onPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await controller.loadStoriesByShelter(widget.shelterId);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.stories.length,
        itemBuilder: (context, index) {
          final story = controller.stories[index];
          return _buildStoryCard(context, story, controller);
        },
      ),
    );
  }

  Widget _buildStoryCard(
      BuildContext context, SuccessStory story, SuccessStoryController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (story.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: story.imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Icon(Iconsax.gallery_slash,
                          size: 40, color: Colors.grey.shade400),
                    ),
                  ),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackgroundColor,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  story.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.onBackgroundColor.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Iconsax.calendar,
                            size: 14, color: Colors.grey.shade500),
                        SizedBox(width: 4),
                        Text(
                          _formatDate(story.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Iconsax.edit,
                              size: 20, color: AppTheme.primaryColor),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditStoryScreen(
                                  shelterId: widget.shelterId,
                                  story: story,
                                ),
                              ),
                            ).then((_) {
                              context
                                  .read<SuccessStoryController>()
                                  .loadStoriesByShelter(widget.shelterId);
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Iconsax.trash,
                              size: 20, color: AppTheme.errorColor),
                          onPressed: () =>
                              _deleteStory(context, story, controller),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStory(BuildContext context, SuccessStory story,
      SuccessStoryController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: AppTheme.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete Story',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.onBackgroundColor,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Are you sure you want to delete this success story?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.onBackgroundColor.withOpacity(0.7),
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.onBackgroundColor,
                    ),
                    child: Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      final success = await controller.deleteSuccessStory(story.storyId);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Story deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        await controller.loadStoriesByShelter(widget.shelterId); // refresh list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete story: ${controller.error}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}
