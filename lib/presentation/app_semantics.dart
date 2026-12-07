import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Keeps the web accessibility tree available without an invisible opt-in.
class AppSemantics extends StatefulWidget {
  const AppSemantics({super.key, required this.enabled, required this.child});
  final bool enabled;
  final Widget child;

  @override
  State<AppSemantics> createState() => _AppSemanticsState();
}

class _AppSemanticsState extends State<AppSemantics> {
  SemanticsHandle? handle;

  void updateHandle() {
    if (widget.enabled) {
      handle ??= SemanticsBinding.instance.ensureSemantics();
    } else {
      handle?.dispose();
      handle = null;
    }
  }

  @override
  void initState() {
    super.initState();
    updateHandle();
  }

  @override
  void didUpdateWidget(covariant AppSemantics oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateHandle();
  }

  @override
  void dispose() {
    handle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
