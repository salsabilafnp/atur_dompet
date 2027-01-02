import 'package:material_ui/material_ui.dart';

class SectionTabItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SectionTabItem({required this.value, required this.label, this.icon});
}

class SectionTab<T> extends StatelessWidget {
  final List<SectionTabItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final double borderWidth;
  final double verticalPadding;

  const SectionTab({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.borderWidth = 2,
    this.verticalPadding = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.map((item) {
        final isSelected = item.value == selectedValue;
        final fgColor = isSelected ? Colors.white : Colors.black;

        return Expanded(
          child: InkWell(
            onTap: () => onChanged(item.value),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: verticalPadding,
                horizontal: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.white,
                border: Border.all(color: Colors.black, width: borderWidth),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icon != null) ...[
                    Icon(item.icon, size: 15, color: fgColor),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      item.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
