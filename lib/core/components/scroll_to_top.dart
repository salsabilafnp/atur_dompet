import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:material_ui/material_ui.dart';

/// Menampilkan tombol "ke atas" setelah daftar digulir.
class ScrollToTop extends StatefulWidget {
  final Widget Function(ScrollController controller) builder;

  const ScrollToTop({super.key, required this.builder});

  @override
  State<ScrollToTop> createState() => _ScrollToTopState();
}

class _ScrollToTopState extends State<ScrollToTop> {
  final _controller = ScrollController();
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final visible = _controller.offset > 300;
      if (visible != _visible) setState(() => _visible = visible);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: widget.builder(_controller)),
        if (_visible)
          Positioned(
            left: 16,
            bottom: 16,
            child: IconButton.filled(
              tooltip: Dictionary.toTop,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.arrow_upward),
              onPressed: () => _controller.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              ),
            ),
          ),
      ],
    );
  }
}
