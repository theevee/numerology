import 'package:flutter/widgets.dart';

/// A FutureBuilder that only re-runs [load] when [version] changes, instead
/// of on every rebuild.
class VersionedFutureBuilder<T> extends StatefulWidget {
  final Object version;
  final Future<T> Function() load;
  final AsyncWidgetBuilder<T> builder;

  const VersionedFutureBuilder({
    super.key,
    required this.version,
    required this.load,
    required this.builder,
  });

  @override
  State<VersionedFutureBuilder<T>> createState() =>
      _VersionedFutureBuilderState<T>();
}

class _VersionedFutureBuilderState<T> extends State<VersionedFutureBuilder<T>> {
  late Future<T> _future = widget.load();

  @override
  void didUpdateWidget(covariant VersionedFutureBuilder<T> old) {
    super.didUpdateWidget(old);
    if (old.version != widget.version) _future = widget.load();
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<T>(future: _future, builder: widget.builder);
}
