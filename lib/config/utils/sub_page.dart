import 'package:atur_dompet/config/utils/route.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SubPage extends StatefulWidget {
  final Widget Function() builder;

  const SubPage({super.key, required this.builder});

  @override
  State<SubPage> createState() => _SubPageState();
}

class _SubPageState extends State<SubPage> {
  bool? _redirect;
  late final Widget _page = widget.builder();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_redirect != null) return;

    _redirect = kIsWeb && (ModalRoute.of(context)?.isFirst ?? false);
    if (_redirect!) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Get.offAllNamed(RouteNames.home),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _redirect!
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : _page;
}
