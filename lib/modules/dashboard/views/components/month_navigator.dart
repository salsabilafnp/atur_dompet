import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/square_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class MonthNavigator extends StatelessWidget {
  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthNavigator({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SquareButton(
            onClick: onPrevious,
            icon: Icons.chevron_left,
            tooltip: Dictionary.hintPrevMonth,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    DateFormat('MMM yyyy', 'en_EN').format(month).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(letterSpacing: 0.2),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.calendar_today, size: 15),
              ],
            ),
          ),
          SquareButton(
            onClick: onNext,
            icon: Icons.chevron_right,
            tooltip: Dictionary.hintNextMonth,
          ),
        ],
      ),
    );
  }
}
