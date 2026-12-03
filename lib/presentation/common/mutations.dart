import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Runs a user action wrapped in a Riverpod [Mutation].
///
/// Guards against duplicate taps in the same frame before the button disables, and catches errors so the view can
/// surface failure feedback by watching `mutation.hasError`.
Future<void> runMutation<ResultT>(
  Ref ref,
  Mutation<ResultT> mutation,
  Future<ResultT> Function(MutationTransaction tsx) action,
) async {
  if (ref.read(mutation).isPending) return;
  try {
    await mutation.run(ref, action);
  } catch (_) {
    // Failure is reported to the view through the Mutation state.
  }
}
