import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../utils/room_theme.dart';

/// Flat page background used by every screen.
class RoomBackground extends StatelessWidget {
  final Widget child;
  final bool deep;

  const RoomBackground({super.key, required this.child, this.deep = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: deep ? RoomColors.backgroundDeep : RoomColors.background,
        child: child,
      ),
    );
  }
}

/// Flat card for grouped content.
class RoomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  final double radius;

  const RoomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.color,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? RoomColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? RoomColors.border,
          width: borderColor == null ? 1 : 1.6,
        ),
      ),
      child: child,
    );
  }
}

/// Small rounded icon button (back, settings, copy ...).
class RoomIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const RoomIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

/// Top bar of a page: back button, title, optional subtitle and trailing chip.
class RoomHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  const RoomHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (onBack != null) ...[
            RoomIconButton(icon: Icons.chevron_left_rounded, onTap: onBack!),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: RoomText.heading(size: 20)),
                if (subtitle != null)
                  Text(subtitle!, style: RoomText.body(size: 12)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Bottom bar with the page's main buttons. Handles the phone's bottom inset.
/// Several children sit side by side, or stacked if [stacked] is true.
class RoomFooter extends StatelessWidget {
  final List<Widget> children;
  final bool stacked;

  const RoomFooter({super.key, required this.children, this.stacked = false});

  @override
  Widget build(BuildContext context) {
    final asColumn = stacked || children.length == 1;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(SizedBox(width: asColumn ? 0 : 12, height: asColumn ? 12 : 0));
      }
      items.add(asColumn ? children[i] : Expanded(child: children[i]));
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.20),
        border: const Border(top: BorderSide(color: RoomColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: asColumn
              ? Column(mainAxisSize: MainAxisSize.min, children: items)
              : Row(children: items),
        ),
      ),
    );
  }
}

/// Centers content vertically, and scrolls if the screen is too short.
class CenteredScroll extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const CenteredScroll({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, box.maxHeight - padding.vertical),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Main (filled) button. Flat fill, gold by default.
class RoomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final double height;

  const RoomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.color = RoomColors.gold,
    this.textColor = RoomColors.onGold,
    this.height = 50,
  });

  @override
  State<RoomButton> createState() => _RoomButtonState();
}

class _RoomButtonState extends State<RoomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Container(
            height: widget.height,
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: widget.textColor, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    overflow: TextOverflow.ellipsis,
                    style: RoomText.heading(size: 15)
                        .copyWith(color: widget.textColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary button: flat, with a thin border.
class RoomGhostButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  const RoomGhostButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: RoomColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RoomColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 19),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    style: RoomText.heading(size: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Round avatar showing the player's first letter on their chosen colour.
class RoomAvatar extends StatelessWidget {
  final String name;
  final Color color;
  final double size;

  const RoomAvatar({
    super.key,
    required this.name,
    this.color = RoomColors.gold,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Text(
        initial,
        style: RoomText.heading(size: size * 0.42)
            .copyWith(color: RoomColors.onGold),
      ),
    );
  }
}

/// Small bordered label, for example the game name in a header.
class GameChip extends StatelessWidget {
  final String label;
  final Color color;

  const GameChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: RoomText.heading(size: 12).copyWith(color: color),
      ),
    );
  }
}