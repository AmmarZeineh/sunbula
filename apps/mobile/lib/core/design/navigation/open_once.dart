import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../motion/sunbula_page_route.dart';

/// The places that are opening something right now, by their route (or, for
/// a context under no route, by its navigator).
final Expando<bool> _opening = Expando<bool>('opening');

/// How many [openOnce] calls are running their `open` right now. Above zero,
/// a call comes from inside one that a tap was already let through for.
int _running = 0;

/// Runs [open], which pushes a page or shows a sheet from a tap, unless the
/// tap's own screen has already opened something: a fast double tap opens
/// one page, not two.
///
/// A second tap is dropped while the first one's page or sheet is above the
/// screen of [context] (it is then no longer the current route), and for the
/// one frame it can take to get there (the router adds its pages on the next
/// frame). Returns what [open] returns, or null for a dropped tap.
///
/// A call made while another one runs its [open] (a row that guards its tap
/// and hands it to a callback that guards it again, as a tab's row and the
/// router both do) is the same tap and always goes through, even from a
/// screen that is covered: the outer call has already let it through, and
/// dropping it there would leave the tap opening nothing at all. So it is
/// safe to guard both where a tap lands and where it navigates.
///
/// Use it in every tap handler that opens a route. Not for what opens by
/// itself, such as a sheet shown when a screen starts.
T? openOnce<T>(BuildContext context, T Function() open) {
  final route = ModalRoute.of(context);
  final Object origin = route ?? Navigator.maybeOf(context) ?? context;
  if (_running == 0) {
    if (route != null && !route.isCurrent) {
      return null;
    }
    if (_opening[origin] ?? false) {
      return null;
    }
  }
  _opening[origin] = true;
  SchedulerBinding.instance
    ..addPostFrameCallback((_) => _opening[origin] = null)
    ..ensureVisualUpdate();
  _running++;
  try {
    return open();
  } finally {
    _running--;
  }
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
