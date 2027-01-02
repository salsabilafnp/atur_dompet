import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class AppBottomSheet {
  const AppBottomSheet._();

  static Future<T?> show<T>({
    required Widget child,
    BuildContext? context,
    double maxHeightFactor = 0.75,
    bool isScrollable = true,
  }) {
    final ctx = context ?? Get.context;
    final bottomInset = ctx != null
        ? MediaQuery.of(ctx).viewInsets.bottom
        : 0.0;
    final screenHeight = ctx != null ? MediaQuery.of(ctx).size.height : 800.0;

    return Get.bottomSheet<T>(
      isScrollControlled: true,
      Container(
        padding: EdgeInsets.only(
          left: 15,
          right: 15,
          top: 20,
          bottom: bottomInset + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.black, width: 3)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: screenHeight * maxHeightFactor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 15),
              // Content
              Flexible(
                child: isScrollable
                    ? SingleChildScrollView(child: child)
                    : child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
