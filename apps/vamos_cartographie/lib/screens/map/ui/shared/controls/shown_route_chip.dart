import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/data_credit.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/bikes_on_board_icon.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/route_display.dart';

/// L'itinéraire dont la carte montre le tracé : son nom, et une croix pour
/// l'enlever. La toucher dit si la ligne prend les vélos, et la source du tracé. Rien tant qu'aucun n'est choisi.
class ShownRouteChip extends ConsumerWidget {
  const ShownRouteChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(shownRouteProvider);
    if (route == null) return const SizedBox.shrink();
    final trace = ref.watch(routeTraceProvider(route.id));

    return InputChip(
      elevation: 3,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: Theme.of(context).colorScheme.surface,
      avatar: trace.hasError
          ? Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            )
          : trace.isLoading
          ? const CircularProgressIndicator(strokeWidth: 2)
          : Icon(route.routeDisplay.icon),
      label: Text(
        trace.hasError ? context.l10n.routeTraceUnavailable : route.name,
        overflow: TextOverflow.ellipsis,
      ),
      onPressed: () => showDataCredit(
        context,
        about: route.isTransitLine
            ? bikesDisplay(route.bikes, context.l10n).label
            : null,
      ),
      onDeleted: ref.read(shownRouteProvider.notifier).clear,
    );
  }
}
