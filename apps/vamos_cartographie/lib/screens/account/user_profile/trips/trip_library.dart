import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/account/user_profile/trips/create_trip_card.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_card.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_list_view.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class TripLibrary extends StatelessWidget {
  /// Lecture seule : ouvrir un voyage, et le retirer des favoris si
  /// [onRemoveFavorite] est fourni (bibliothèque de favoris).
  const TripLibrary.viewer({
    super.key,
    required this.trips,
    required this.onOpenTrip,
    this.isLoading = false,
    this.hasError = false,
    this.onRetry,
    this.onRemoveFavorite,
  }) : onCreateTrip = null,
       onDeleteTrip = null;

  /// Édition : ouvrir, créer et supprimer.
  const TripLibrary.editor({
    super.key,
    required this.trips,
    required this.onOpenTrip,
    required this.onCreateTrip,
    required this.onDeleteTrip,
    this.isLoading = false,
    this.hasError = false,
    this.onRetry,
  }) : onRemoveFavorite = null;

  final List<TripSummary> trips;
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;
  final ValueChanged<Trip> onOpenTrip;
  final VoidCallback? onCreateTrip;
  final ValueChanged<TripId>? onDeleteTrip;
  final ValueChanged<TripId>? onRemoveFavorite;

  bool get _canEdit => onCreateTrip != null || onDeleteTrip != null;

  @override
  Widget build(BuildContext context) {
    final showEmptyMessage =
        trips.isEmpty && !isLoading && !hasError && !_canEdit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TripLibraryHeader(
          count: trips.length,
          isLoading: isLoading,
          hasError: hasError,
          onRetry: onRetry,
        ),
        const SizedBox(height: 16),
        if (showEmptyMessage)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(context.l10n.tripLibraryEmpty)),
          )
        else
          _TripGrid(
            trips: trips,
            onOpenTrip: onOpenTrip,
            onCreateTrip: onCreateTrip,
            onDeleteTrip: onDeleteTrip,
            onRemoveFavorite: onRemoveFavorite,
          ),
      ],
    );
  }
}

class _TripLibraryHeader extends StatelessWidget {
  const _TripLibraryHeader({
    required this.count,
    required this.isLoading,
    required this.hasError,
    this.onRetry,
  });

  final int count;
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Pas de compteur trompeur ("0 voyage") tant que rien n'est chargé.
    final showCount = !(isLoading && count == 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.tripLibraryTitle,
                style: textTheme.titleLarge,
              ),
            ),
            if (showCount)
              Text(
                context.l10n.tripCount(count),
                style: textTheme.bodySmall,
              ),
            const CompactTripsButton(),
          ],
        ),
        const SizedBox(height: 8),
        if (isLoading) const LinearProgressIndicator(),
        if (hasError)
          Row(
            children: [
              Expanded(child: Text(context.l10n.tripLibraryLoadFailed)),
              TextButton(onPressed: onRetry, child: Text(context.l10n.commonRetry)),
            ],
          ),
      ],
    );
  }
}

class _TripGrid extends ConsumerWidget {
  const _TripGrid({
    required this.trips,
    required this.onOpenTrip,
    this.onCreateTrip,
    this.onDeleteTrip,
    this.onRemoveFavorite,
  });

  final List<TripSummary> trips;
  final ValueChanged<Trip> onOpenTrip;
  final VoidCallback? onCreateTrip;
  final ValueChanged<TripId>? onDeleteTrip;
  final ValueChanged<TripId>? onRemoveFavorite;

  Widget _card(TripSummary summary, {required bool compact}) => TripCard(
    compact: compact,
    tripSummary: summary,
    onTap: () => onOpenTrip(summary.trip),
    onDelete: onDeleteTrip == null
        ? null
        : () => onDeleteTrip!(summary.trip.id),
    onRemoveFavorite: onRemoveFavorite == null
        ? null
        : () => onRemoveFavorite!(summary.trip.id),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(compactTripsProvider)) {
      final height = TripCard.rowHeight(context);
      return Column(
        spacing: TripCard.rowSpacing,
        children: [
          if (onCreateTrip != null)
            SizedBox(
              height: height,
              child: CreateTripCard(onTap: onCreateTrip!, compact: true),
            ),
          for (final summary in trips)
            SizedBox(height: height, child: _card(summary, compact: true)),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        const targetCardWidth = 180.0;
        const cardAspectRatio = 0.78; // largeur / hauteur

        // Au moins 2 colonnes, plus si l'écran est large (tablette, desktop).
        final columns =
            ((constraints.maxWidth + spacing) / (targetCardWidth + spacing))
                .floor()
                .clamp(2, 6);
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final cardHeight = cardWidth / cardAspectRatio;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            if (onCreateTrip != null)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: CreateTripCard(onTap: onCreateTrip!),
              ),
            for (final summary in trips)
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: _card(summary, compact: false),
              ),
          ],
        );
      },
    );
  }
}
