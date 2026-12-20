import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_insights_provider.dart';
import 'package:vamos_cartographie/data/trip/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/screens/map/entities/common/elevation_chart.dart';
import 'package:vamos_cartographie/screens/map/entities/common/stats/stat_item.dart';
import 'package:vamos_cartographie/screens/map/entities/trip/sheet_pages/stats/route_insights_labels.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';

/// Le parcours d'une modalité à pied ou à vélo : profil d'élévation, nature
/// des voies (type de route, revêtement, aménagement cyclable).
///
/// Ces informations sont calculées par le serveur APRÈS le tracé : elles
/// peuvent manquer, ou être périmées si la route a changé depuis. Le
/// propriétaire peut alors relancer le calcul.
class MobilityInsightsPanel extends ConsumerStatefulWidget {
  const MobilityInsightsPanel({
    super.key,
    required this.tripId,
    required this.mobility,
    required this.editable,
  });

  final TripId tripId;
  final MobilityType mobility;
  final bool editable;

  @override
  ConsumerState<MobilityInsightsPanel> createState() =>
      _MobilityInsightsPanelState();
}

class _MobilityInsightsPanelState extends ConsumerState<MobilityInsightsPanel> {
  bool _busy = false;
  String? _failure;

  Future<void> _recompute() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final failure = await recomputeRouteInsights(ref, widget.tripId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failure = failure == null
          ? null
          : context.l10n.insightsRecomputeFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!insightsMobilities.contains(widget.mobility)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final async = ref.watch(routeInsightsProvider(widget.tripId));

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, _) => _Notice(
        icon: Icons.cloud_off_outlined,
        message: context.l10n.insightsLoadFailed,
        action: _RecomputeButton(
          label: context.l10n.commonRetry,
          busy: false,
          onPressed: () => ref.invalidate(routeInsightsProvider(widget.tripId)),
        ),
      ),
      data: (insights) {
        final mobility = insights?.of(widget.mobility);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 28),
            Text(
              context.l10n.insightsTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (insights == null)
              _Notice(
                icon: Icons.hourglass_empty,
                message: context.l10n.insightsNotComputed,
                action: widget.editable
                    ? _RecomputeButton(
                        label: context.l10n.insightsCompute,
                        busy: _busy,
                        onPressed: _recompute,
                      )
                    : null,
              )
            else ...[
              if (insights.isStale)
                _Notice(
                  icon: Icons.update,
                  message: context.l10n.insightsStale,
                  action: widget.editable
                      ? _RecomputeButton(
                          label: context.l10n.insightsRecompute,
                          busy: _busy,
                          onPressed: _recompute,
                        )
                      : null,
                ),
              _ElevationSection(
                mobility: mobility,
                error: insights.elevationError,
                color: widget.mobility.display.color,
                recompute: widget.editable
                    ? _RecomputeButton(
                        label: context.l10n.commonRetry,
                        busy: _busy,
                        onPressed: _recompute,
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              _WaysSection(
                mobility: mobility,
                kind: widget.mobility,
                error: insights.waysError,
                recompute: widget.editable
                    ? _RecomputeButton(
                        label: context.l10n.commonRetry,
                        busy: _busy,
                        onPressed: _recompute,
                      )
                    : null,
              ),
            ],
            if (_failure != null) ...[
              const SizedBox(height: 8),
              Text(
                _failure!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Élévation
// ---------------------------------------------------------------------------

class _ElevationSection extends StatelessWidget {
  const _ElevationSection({
    required this.mobility,
    required this.error,
    required this.color,
    required this.recompute,
  });

  final MobilityInsights? mobility;
  final String? error;
  final Color color;
  final Widget? recompute;

  @override
  Widget build(BuildContext context) {
    final m = mobility;
    if (m == null || !m.hasElevation) {
      return _Notice(
        icon: Icons.terrain,
        message: error == null
            ? context.l10n.insightsNoElevation
            : context.l10n.insightsElevationFailed,
        action: recompute,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _MiniFigure(
                icon: Icons.trending_up,
                label: context.l10n.ascent,
                value: _meters(context.l10n, m.ascentM),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MiniFigure(
                icon: Icons.trending_down,
                label: context.l10n.descent,
                value: _meters(context.l10n, m.descentM),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ElevationChart(points: m.profile, color: color),
        if (error != null) ...[
          const SizedBox(height: 8),
          _Notice(
            icon: Icons.info_outline,
            message: context.l10n.insightsElevationFailed,
          ),
        ],
      ],
    );
  }
}

String _meters(AppLocalizations l10n, double? v) =>
    v == null ? '—' : l10n.meters(v);

class _MiniFigure extends StatelessWidget {
  const _MiniFigure({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleSmall),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Altitude en fonction de la distance : aire sous la courbe, altitudes
/// extrêmes à gauche, distance totale en bas à droite.
// ---------------------------------------------------------------------------
// Nature des voies
// ---------------------------------------------------------------------------

class _WaysSection extends StatelessWidget {
  const _WaysSection({
    required this.mobility,
    required this.kind,
    required this.error,
    required this.recompute,
  });

  final MobilityInsights? mobility;
  final MobilityType kind;
  final String? error;
  final Widget? recompute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = mobility;
    if (m == null || !m.hasWays) {
      return _Notice(
        icon: Icons.alt_route,
        message: error == null
            ? context.l10n.insightsNoWays
            : context.l10n.insightsWaysFailed,
        action: recompute,
      );
    }

    final total = m.totalM ?? 0;
    final analyzed = m.analyzedM ?? 0;
    final coverage = total > 0 ? (analyzed / total).clamp(0.0, 1.0) : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ShareList(
          title: context.l10n.insightsRoadKind,
          shares: m.roadKinds,
          label: (key) => roadKindLabel(context.l10n, key),
        ),
        if (kind == MobilityType.bike && m.cycleInfrastructure.isNotEmpty) ...[
          const SizedBox(height: 16),
          _ShareList(
            title: context.l10n.insightsCycle,
            shares: m.cycleInfrastructure,
            label: (key) => cycleLabel(context.l10n, key),
          ),
        ],
        const SizedBox(height: 16),
        _ShareList(
          title: context.l10n.insightsSurface,
          shares: m.surfaces,
          label: (key) => surfaceLabel(context.l10n, key),
        ),
        if (coverage < 0.99) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.insightsCoverage((coverage * 100).round()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 8),
          _Notice(
            icon: Icons.info_outline,
            message: context.l10n.insightsWaysFailed,
            action: recompute,
          ),
        ],
      ],
    );
  }
}

/// Une répartition : barre empilée, puis une ligne par catégorie.
class _ShareList extends StatelessWidget {
  const _ShareList({
    required this.title,
    required this.shares,
    required this.label,
  });

  final String title;
  final List<WayShare> shares;
  final String Function(String key) label;

  static const _maxRows = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = shares.fold(0.0, (sum, s) => sum + s.lengthM);
    if (total <= 0) return const SizedBox.shrink();

    final shown = shares.take(_maxRows).toList();
    final restM = shares.skip(_maxRows).fold(0.0, (sum, s) => sum + s.lengthM);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                for (final s in shown)
                  Expanded(
                    flex: max(1, (s.lengthM / total * 1000).round()),
                    child: ColoredBox(color: shareColor(context, s.key)),
                  ),
                if (restM > 0)
                  Expanded(
                    flex: max(1, (restM / total * 1000).round()),
                    child: ColoredBox(color: theme.colorScheme.outlineVariant),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final s in shown)
          _ShareRow(
            color: shareColor(context, s.key),
            label: label(s.key),
            ratio: s.lengthM / total,
            lengthM: s.lengthM,
          ),
        if (restM > 0)
          _ShareRow(
            color: theme.colorScheme.outlineVariant,
            label: context.l10n.insightsOthers,
            ratio: restM / total,
            lengthM: restM,
          ),
      ],
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.color,
    required this.label,
    required this.ratio,
    required this.lengthM,
  });

  final Color color;
  final String label;
  final double ratio;
  final double lengthM;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          CircleAvatar(radius: 5, backgroundColor: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(
            context.l10n.shareOfLength(
              (ratio * 100).round(),
              formatDistance(context.l10n, lengthM),
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Messages et recalcul
// ---------------------------------------------------------------------------

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}

class _RecomputeButton extends StatelessWidget {
  const _RecomputeButton({
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    onPressed: busy ? null : onPressed,
    icon: busy
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.refresh, size: 18),
    label: Text(label),
    style: FilledButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
  );
}
