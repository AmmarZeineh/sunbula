import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'children_bloc.dart';

/// Loads every child's record of the [ChildrenBloc] above [context] again,
/// and returns once all have answered. A child that fails shows its retry on
/// its own row.
Future<void> refreshChildren(BuildContext context) async {
  final done = Completer<void>();
  context.read<ChildrenBloc>().add(ChildrenRefreshed(done: done));
  await done.future;
}
