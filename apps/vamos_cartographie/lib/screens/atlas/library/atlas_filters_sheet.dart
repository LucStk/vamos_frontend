import 'package:discovery_application/discovery_application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_editor/path_editor.dart' show MobilityType;
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';

/// Les crans des curseurs : serrés pour les petits voyages, les plus
/// nombreux. Aux deux bouts, aucune limite.
const _days = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30];
const _kilometers = [0, 5, 10, 25, 50, 100, 250, 500, 1000];

/// Ouvre les filtres des voyages de l'Atlas.
Future<void> showAtlasFilters(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => const _FiltersSheet(),
    );

class _FiltersSheet extends ConsumerStatefulWidget {
  const _FiltersSheet();

  @override
  ConsumerState<_FiltersSheet> createState() => _FiltersSheetState();
}

/// Un brouillon, qui ne devient le filtre qu'à « Appliquer » : chaque filtre
/// est une requête.
class _FiltersSheetState extends ConsumerState<_FiltersSheet> {
  late final Set<MobilityType> _mobilities;
  late RangeValues _dayRange;
  late RangeValues _kmRange;

  @override
  void initState() {
    super.initState();
    final filters = ref.read(atlasFiltersProvider);
    _mobilities = {...filters.mobilities};
    _dayRange = _range(_days, filters.minDays, filters.maxDays);
    _kmRange = _range(_kilometers, filters.minLengthKm, filters.maxLengthKm);
  }

  static RangeValues _range(List<int> steps, num? min, num? max) => RangeValues(
    min == null ? 0 : steps.indexOf(min.toInt()).toDouble(),
    (max == null ? steps.length - 1 : steps.indexOf(max.toInt())).toDouble(),
  );

  /// La borne que donne un curseur ; `null` s'il est à son bout.
  static int? _min(List<int> steps, RangeValues range) =>
      range.start == 0 ? null : steps[range.start.round()];

  static int? _max(List<int> steps, RangeValues range) =>
      range.end == steps.length - 1 ? null : steps[range.end.round()];

  void _apply(TripDiscoveryFilters filters) {
    ref.read(atlasFiltersProvider.notifier).set(filters);
    Navigator.of(context).pop();
  }

  String _label(
    List<int> steps,
    RangeValues range,
    String Function(int) format,
  ) {
    final l10n = context.l10n;
    final min = _min(steps, range);
    final max = _max(steps, range);
    return switch ((min, max)) {
      (null, null) => l10n.filterAny,
      (final min?, null) => l10n.filterAtLeast(format(min)),
      (null, final max?) => l10n.filterAtMost(format(max)),
      (final min?, final max?) when min == max => format(min),
      (final min?, final max?) => l10n.filterBetween(format(min), format(max)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    Widget title(String text, [String? value]) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(text, style: theme.textTheme.titleSmall)),
          if (value != null) Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );

    Widget slider(
      List<int> steps,
      RangeValues range,
      ValueChanged<RangeValues> onChanged,
    ) => RangeSlider(
      values: range,
      max: steps.length - 1,
      divisions: steps.length - 1,
      onChanged: (range) => setState(() => onChanged(range)),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title(l10n.filterMainMobility),
            Wrap(
              spacing: 8,
              children: [
                for (final type in MobilityType.values)
                  if (type != MobilityType.unknown)
                    FilterChip(
                      avatar: Icon(type.display.icon),
                      showCheckmark: false,
                      label: Text(type.display.label(l10n)),
                      selected: _mobilities.contains(type),
                      onSelected: (on) => setState(
                        () => on
                            ? _mobilities.add(type)
                            : _mobilities.remove(type),
                      ),
                    ),
              ],
            ),
            title(
              l10n.filterDuration,
              _label(_days, _dayRange, l10n.tripDaysCount),
            ),
            slider(_days, _dayRange, (range) => _dayRange = range),
            title(
              l10n.filterDistance,
              _label(
                _kilometers,
                _kmRange,
                (km) => l10n.kilometers(km, fractionDigits: 0),
              ),
            ),
            slider(_kilometers, _kmRange, (range) => _kmRange = range),
            const SizedBox(height: 12),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => _apply(TripDiscoveryFilters.none),
                  child: Text(l10n.filterReset),
                ),
                FilledButton(
                  onPressed: () => _apply(
                    TripDiscoveryFilters(
                      mobilities: _mobilities,
                      minDays: _min(_days, _dayRange),
                      maxDays: _max(_days, _dayRange),
                      minLengthKm: _min(_kilometers, _kmRange)?.toDouble(),
                      maxLengthKm: _max(_kilometers, _kmRange)?.toDouble(),
                    ),
                  ),
                  child: Text(l10n.filterApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
