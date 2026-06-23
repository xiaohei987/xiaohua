import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_config.dart';
import '../models/user.dart';

/// A unified avatar widget that handles three display modes:
///
/// 1. **Custom image** — `user.avatar` starts with `http` or `/` → network image
/// 2. **Preset color** — `user.avatar` parses as int → colored circle with icon
/// 3. **Initial letter** — none of the above → gradient circle with first letter
///
/// Network image loading failures automatically fall back to the initial letter.
class UserAvatar extends StatelessWidget {
  final User? user;
  final double size;
  final VoidCallback? onTap;
  final bool circular;

  const UserAvatar({
    super.key,
    required this.user,
    this.size = 40,
    this.onTap,
    this.circular = false,
  });

  BorderRadiusGeometry get _radius => circular
      ? BorderRadius.circular(size / 2)
      : BorderRadius.circular(size * 0.35);

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();
    if (onTap == null) return content;

    return GestureDetector(
      onTap: onTap,
      child: content,
    );
  }

  Widget _buildContent() {
    if (user == null) return _buildInitialFallback('?');

    final avatar = user!.avatar;

    // Mode 1: Custom image URL
    if (avatar != null &&
        (avatar.startsWith('http') || avatar.startsWith('/'))) {
      final url = avatar.startsWith('http')
          ? avatar
          : '${Uri.parse(AppConfig.apiBase).origin}$avatar';
      final initial = user!.displayName.characters.first.toUpperCase();
      return _buildNetworkAvatar(url, initial);
    }

    // Mode 2: Preset color (stored as integer string)
    final avatarValue = int.tryParse(avatar ?? '');
    if (avatarValue != null) {
      return _buildColorAvatar(Color(avatarValue));
    }

    // Mode 3: Initial letter fallback
    final initial = user!.displayName.characters.first.toUpperCase();
    return _buildInitialFallback(initial);
  }

  Widget _buildNetworkAvatar(String url, String initial) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildInitialFallback(initial),
        ),
      ),
    );
  }

  Widget _buildColorAvatar(Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(Icons.person, size: size * 0.5, color: Colors.white),
    );
  }

  Widget _buildInitialFallback(String initial) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.45,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
