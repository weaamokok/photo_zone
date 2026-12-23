import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state_message.dart';

/// Renders an [AsyncValue] with the app's loading and error states, so each
/// screen only describes its data.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.data,
    this.isEmpty,
    this.empty,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  /// When given with [empty], data that passes this check shows [empty].
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    // Data wins over a later error, so a failed refresh keeps showing what
    // was already on screen.
    if (value.hasValue) {
      final current = value.requireValue;
      final showEmpty = empty != null && (isEmpty?.call(current) ?? false);
      return showEmpty ? empty! : data(current);
    }
    if (value.hasError) return const StateMessage.error();
    return const Center(child: CircularProgressIndicator.adaptive());
  }
}
