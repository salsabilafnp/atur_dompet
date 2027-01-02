import 'package:material_ui/material_ui.dart';

class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.onClick,
    required this.icon,
    required this.tooltip,
    this.colorBtn,
  });

  final VoidCallback onClick;
  final IconData icon;
  final String tooltip;
  final Color? colorBtn;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = colorBtn ?? Colors.black;

    return IconButton.outlined(
      onPressed: onClick,
      alignment: Alignment.center,
      style: IconButton.styleFrom(
        side: BorderSide(color: effectiveColor, width: 3),
        shape: const RoundedRectangleBorder(),
      ),
      icon: Icon(icon, color: effectiveColor),
      tooltip: tooltip,
    );
  }
}
