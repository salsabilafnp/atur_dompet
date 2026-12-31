import 'package:flutter/material.dart';

class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.onClick,
    required this.icon,
    required this.tooltip,
  });

  final VoidCallback onClick;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      onPressed: onClick,
      alignment: Alignment.center,
      style: IconButton.styleFrom(
        side: const BorderSide(color: Colors.black, width: 3),
        shape: const RoundedRectangleBorder(),
      ),
      icon: Icon(icon),
      tooltip: tooltip,
    );
  }
}
