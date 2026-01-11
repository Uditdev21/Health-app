import 'package:flutter/material.dart';
import 'package:health/services/sound_service.dart';

final _soundService = SoundService();

/// ElevatedButton with sound effect
class SoundElevatedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;

  const SoundElevatedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed == null
          ? null
          : () {
              _soundService.playButtonClick();
              onPressed!();
            },
      style: style,
      child: child,
    );
  }
}

/// TextButton with sound effect
class SoundTextButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;

  const SoundTextButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed == null
          ? null
          : () {
              _soundService.playButtonClick();
              onPressed!();
            },
      style: style,
      child: child,
    );
  }
}

/// OutlinedButton with sound effect
class SoundOutlinedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;

  const SoundOutlinedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed == null
          ? null
          : () {
              _soundService.playButtonClick();
              onPressed!();
            },
      style: style,
      child: child,
    );
  }
}

/// IconButton with sound effect
class SoundIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final double? iconSize;
  final Color? color;
  final String? tooltip;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;

  const SoundIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.iconSize,
    this.color,
    this.tooltip,
    this.padding,
    this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed == null
          ? null
          : () {
              _soundService.playButtonClick();
              onPressed!();
            },
      icon: icon,
      iconSize: iconSize,
      color: color,
      tooltip: tooltip,
      padding: padding,
      constraints: constraints,
    );
  }
}

/// GestureDetector with sound effect
class SoundGestureDetector extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final HitTestBehavior? behavior;

  const SoundGestureDetector({
    super.key,
    required this.child,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.behavior,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap == null
          ? null
          : () {
              _soundService.playButtonClick();
              onTap!();
            },
      onDoubleTap: onDoubleTap == null
          ? null
          : () {
              _soundService.playButtonClick();
              onDoubleTap!();
            },
      onLongPress: onLongPress == null
          ? null
          : () {
              _soundService.playButtonClick();
              onLongPress!();
            },
      behavior: behavior,
      child: child,
    );
  }
}

/// InkWell with sound effect
class SoundInkWell extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final Color? splashColor;
  final Color? highlightColor;

  const SoundInkWell({
    super.key,
    required this.child,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.borderRadius,
    this.splashColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              _soundService.playButtonClick();
              onTap!();
            },
      onDoubleTap: onDoubleTap == null
          ? null
          : () {
              _soundService.playButtonClick();
              onDoubleTap!();
            },
      onLongPress: onLongPress == null
          ? null
          : () {
              _soundService.playButtonClick();
              onLongPress!();
            },
      borderRadius: borderRadius,
      splashColor: splashColor,
      highlightColor: highlightColor,
      child: child,
    );
  }
}

/// FloatingActionButton with sound effect
class SoundFloatingActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final ShapeBorder? shape;

  const SoundFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed == null
          ? null
          : () {
              _soundService.playButtonClick();
              onPressed!();
            },
      tooltip: tooltip,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: elevation,
      shape: shape,
      child: child,
    );
  }
}
