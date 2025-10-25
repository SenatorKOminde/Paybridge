import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class QuickActionButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final String? badgeText;
  final bool isEnabled;
  final bool isCompact;
  final bool showElevation;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.badgeText,
    this.isEnabled = true,
    this.isCompact = false,
    this.showElevation = true,
  });

  @override
  State<QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<QuickActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _elevationController;
  late Animation<double> _elevationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _elevationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(
      begin: 0.0,
      end: 6.0,
    ).animate(CurvedAnimation(
      parent: _elevationController,
      curve: Curves.easeOutCubic,
    ));
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _elevationController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _elevationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.isEnabled) {
      _elevationController.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.isEnabled) {
      _elevationController.reverse();
    }
  }

  void _onTapCancel() {
    if (widget.isEnabled) {
      _elevationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactButton();
    }
    return _buildFullButton();
  }

  Widget _buildFullButton() {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.isEnabled ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _elevationAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: widget.isEnabled
                    ? AppColors.surface
                    : AppColors.greyShades.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isEnabled
                    ? AppColors.withValues(color: widget.color, opacity: 0.2)
                    : AppColors.greyShades.shade300,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isEnabled
                        ? widget.color.withOpacity(0.1)
                        : AppColors.shadow,
                    blurRadius: _elevationAnimation.value * 2,
                    offset: Offset(0, _elevationAnimation.value),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Badge
                  if (widget.badgeText != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: widget.color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          widget.badgeText!,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: widget.isEnabled
                                ? widget.color.withOpacity(0.1)
                                : AppColors.greyShades.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.isEnabled
                                ? widget.color
                                : AppColors.greyShades.shade400,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Title
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: widget.isEnabled
                                ? AppColors.textPrimary
                                : AppColors.textDisabled,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),

                        // Subtitle
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.isEnabled
                                ? AppColors.textSecondary
                                : AppColors.textDisabled,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCompactButton() {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.isEnabled ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _elevationAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.isEnabled
                    ? AppColors.surface
                    : AppColors.greyShades.shade100,
                borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                  color: widget.isEnabled
                      ? AppColors.withValues(color: widget.color, opacity: 0.2)
                      : AppColors.greyShades.shade300,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isEnabled
                        ? AppColors.withValues(color: widget.color, opacity: 0.1)
                        : AppColors.shadow,
                    blurRadius: _elevationAnimation.value * 2,
                    offset: Offset(0, _elevationAnimation.value),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                    color: widget.isEnabled
                        ? AppColors.withValues(color: widget.color, opacity: 0.1)
                        : AppColors.greyShades.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.isEnabled
                          ? widget.color
                          : AppColors.greyShades.shade400,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: widget.isEnabled
                                ? AppColors.textPrimary
                                : AppColors.textDisabled,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            color: widget.isEnabled
                                ? AppColors.textSecondary
                                : AppColors.textDisabled,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Badge
                  if (widget.badgeText != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.badgeText!,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],

                  // Arrow
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: widget.isEnabled
                        ? AppColors.greyShades.shade400
                        : AppColors.greyShades.shade300,
                    size: 16,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Floating variant
class FloatingQuickActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String? tooltip;
  final bool isEnabled;

  const FloatingQuickActionButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    this.tooltip,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: isEnabled ? onTap : null,
      backgroundColor: color,
      foregroundColor: AppColors.white,
      elevation: 6,
      tooltip: tooltip,
      child: Icon(icon),
    );
  }
}
