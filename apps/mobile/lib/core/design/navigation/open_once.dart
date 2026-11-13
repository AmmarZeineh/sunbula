import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../motion/sunbula_page_route.dart';

/// The places that are opening something right now, by their route (or, for
/// a context under no route, by its navigator).
final Expando<bool> _opening = Expando<bool>('opening');

/// Runs [open], which pushes a page or shows a sheet from a tap, unless the
/// tap's own screen has already opened something: a fast double tap opens
/// one page, not two.
///
/// A second tap is dropped while the first one's page or sheet is above the
/// screen of [context] (it is then no longer the current route), and for the
/// one frame it can take to get there (the router adds its pages on the next
/// frame). Returns what [open] returns, or null for a dropped tap.
///
/// Use it in every tap handler that opens a route. Not for what opens by
/// itself, such as a sheet shown when a screen starts.
T? openOnce<T>(BuildContext context, T Function() open) {
  final route = ModalRoute.of(context);
  if (route != null && !route.isCurrent) {
    return null;
  }
  final Object origin = route ?? Navigator.maybeOf(context) ?? context;
  if (_opening[origin] ?? false) {
    return null;
  }
  _opening[origin] = true;
  SchedulerBinding.instance
    ..addPostFrameCallback((_) => _opening[origin] = null)
    ..ensureVisualUpdate();
  return open();
}

/// Pushes the page [builder] builds over the screen of [context], with the
/// app's transition and through [openOnce]: the way a tap opens a page.
/// Completes with what the page pops with; null for a dropped tap.
Future<T?> pushPage<T>(BuildContext context, WidgetBuilder builder) async =>
    openOnce<Future<T?>>(
      context,
      () =>
          Navigator.of(context).push<T>(SunbulaPageRoute<T>(builder: builder)),
    );
