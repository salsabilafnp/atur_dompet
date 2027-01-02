import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:material_ui/material_ui.dart';

class MoneyCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isIncome;

  const MoneyCard({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.isIncome = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: isSelected ? 4 : 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Icon(
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                    color: color,
                    size: 15,
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  FormatHelper.currencyFormatter.format(amount),
                  style: AppTheme.monoTextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
