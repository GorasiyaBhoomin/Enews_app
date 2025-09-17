import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class DebugWidget extends StatefulWidget {
  final Widget child;
  final String name;

  const DebugWidget({
    Key? key,
    required this.child,
    required this.name,
  }) : super(key: key);

  @override
  State<DebugWidget> createState() => _DebugWidgetState();
}

class _DebugWidgetState extends State<DebugWidget> {
  int _rebuildCount = 0;

  @override
  Widget build(BuildContext context) {
    _rebuildCount++;
    if (kDebugMode) {
      print('${widget.name} rebuilt $_rebuildCount times');
    }
    return widget.child;
  }
}

class RebuildCounter extends StatefulWidget {
  final Widget child;
  final String name;

  const RebuildCounter({
    Key? key,
    required this.child,
    required this.name,
  }) : super(key: key);

  @override
  State<RebuildCounter> createState() => _RebuildCounterState();
}

class _RebuildCounterState extends State<RebuildCounter> {
  int _rebuildCount = 0;

  @override
  Widget build(BuildContext context) {
    _rebuildCount++;
    if (kDebugMode) {
      print('${widget.name} rebuilt $_rebuildCount times');
    }
    return widget.child;
  }
}

