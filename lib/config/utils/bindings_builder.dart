import 'package:get/get.dart';

class BindingsBuilder extends BindingsInterface<void> {
  BindingsBuilder(this.builder);

  final void Function() builder;

  @override
  void dependencies() => builder();
}
