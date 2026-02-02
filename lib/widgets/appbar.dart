import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pawfect_care/core/theme.dart';

class CurvedAppBarWithProfile extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int notificationCount;
  final String? profileImageUrl;
  final VoidCallback onNotificationPressed;
  final VoidCallback onProfilePressed;

  const CurvedAppBarWithProfile({
    super.key,
    required this.title,
    this.notificationCount = 0,
    this.profileImageUrl,
    required this.onNotificationPressed,
    required this.onProfilePressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(150);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          top: 40,
          left: 20,
          right: 20,
          bottom: 10,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo and App Name
            Column(
              children: [
                // App Logo
                Image.asset(
                  'assets/images/logo_horizontal.png',
                  fit: BoxFit.cover,
                  width: 200,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Icon(
                      Iconsax.pet,
                      color: AppTheme.primaryColor,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // App Name
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.onPrimaryColor,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Right side icons
            Row(
              children: [
                // Notification Icon with Badge
                Stack(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          Iconsax.notification,
                          color: AppTheme.onPrimaryColor,
                          size: 24,
                        ),
                        onPressed: onNotificationPressed,
                      ),
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 20,
                            minHeight: 20,
                          ),
                          child: Text(
                            notificationCount > 9 ? '9+' : notificationCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 12),

                // Profile Picture
                GestureDetector(
                  onTap: onProfilePressed,
                  child: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: profileImageUrl != null && profileImageUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: profileImageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.white.withOpacity(0.3),
                                child: Icon(
                                  Iconsax.user,
                                  color: AppTheme.onPrimaryColor,
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.white.withOpacity(0.3),
                                child: Icon(
                                  Iconsax.user,
                                  color: AppTheme.onPrimaryColor,
                                ),
                              ),
                            )
                          : Container(
                              color: Colors.white.withOpacity(0.3),
                              child: Icon(
                                Iconsax.user,
                                color: AppTheme.onPrimaryColor,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}