// Compat shims for widgets removed in Flutter 3.x.
// Keeps Step 0 baseline migration mechanical; these usages get refactored
// away in Step 3 (ModifyChannel 분해 + GoRouter).

import 'package:flutter/material.dart';

class RaisedButton extends StatelessWidget {
  const RaisedButton({
    super.key,
    this.onPressed,
    this.color,
    this.shape,
    this.splashColor,
    this.textColor,
    this.padding,
    this.elevation,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color? color;
  final OutlinedBorder? shape;
  final Color? splashColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor ?? Colors.black,
        shape: shape,
        padding: padding,
        elevation: elevation,
        overlayColor: splashColor,
      ),
      child: child,
    );
  }
}

class FlatButton extends StatelessWidget {
  const FlatButton({
    super.key,
    this.onPressed,
    this.color,
    this.textColor,
    this.shape,
    this.padding,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final OutlinedBorder? shape;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        shape: shape,
        padding: padding,
      ),
      child: child,
    );
  }
}
