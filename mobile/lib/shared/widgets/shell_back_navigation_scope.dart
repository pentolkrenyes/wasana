import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Mengelola riwayat tab pada [StatefulNavigationShell] agar tombol Kembali
/// Android kembali ke tab sebelumnya hingga [rootBranchIndex] sebelum keluar.
class ShellBackNavigationScope extends StatefulWidget {
  const ShellBackNavigationScope({
    required this.navigationShell,
    required this.child,
    this.rootBranchIndex = 0,
    this.onRootBack,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final Widget child;
  final int rootBranchIndex;
  final VoidCallback? onRootBack;

  @override
  State<ShellBackNavigationScope> createState() =>
      _ShellBackNavigationScopeState();
}

class _ShellBackNavigationScopeState extends State<ShellBackNavigationScope> {
  late final List<int> _tabHistory;
  late int _lastRecordedIndex;

  @override
  void initState() {
    super.initState();
    _lastRecordedIndex = widget.navigationShell.currentIndex;
    _tabHistory = _lastRecordedIndex == widget.rootBranchIndex
        ? <int>[widget.rootBranchIndex]
        : <int>[widget.rootBranchIndex, _lastRecordedIndex];
  }

  @override
  void didUpdateWidget(covariant ShellBackNavigationScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentIndex = widget.navigationShell.currentIndex;
    if (currentIndex == _lastRecordedIndex) {
      return;
    }

    _lastRecordedIndex = currentIndex;
    if (currentIndex == widget.rootBranchIndex) {
      _tabHistory
        ..clear()
        ..add(widget.rootBranchIndex);
      return;
    }

    _tabHistory
      ..remove(currentIndex)
      ..add(currentIndex);
  }

  void _handleBackPress() {
    if (_tabHistory.length > 1) {
      final nextHistory = List<int>.from(_tabHistory)..removeLast();
      final targetIndex = nextHistory.last;
      setState(() {
        _tabHistory
          ..clear()
          ..addAll(nextHistory);
        _lastRecordedIndex = targetIndex;
      });
      widget.navigationShell.goBranch(targetIndex, initialLocation: false);
      return;
    }

    if (widget.navigationShell.currentIndex != widget.rootBranchIndex) {
      setState(() {
        _tabHistory
          ..clear()
          ..add(widget.rootBranchIndex);
        _lastRecordedIndex = widget.rootBranchIndex;
      });
      widget.navigationShell.goBranch(
        widget.rootBranchIndex,
        initialLocation: false,
      );
      return;
    }

    widget.onRootBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isAtRoot =
        _tabHistory.length <= 1 &&
        widget.navigationShell.currentIndex == widget.rootBranchIndex &&
        widget.onRootBack == null;

    return PopScope(
      canPop: isAtRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        _handleBackPress();
      },
      child: widget.child,
    );
  }
}
