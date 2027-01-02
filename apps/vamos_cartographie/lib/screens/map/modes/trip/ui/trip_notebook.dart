import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';
import 'package:vamos_cartographie/data/trip/content/injection/content_providers.dart';
import 'package:vamos_cartographie/screens/shared/content/content_carousel_picker.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/views/notebook_paper.dart';
import 'package:vamos_cartographie/ui_kit/views/size_reporter.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le carnet du voyage : une feuille posée en bas de l'écran, sa spirale en
/// haut. Repliée, on en voit la tête et, quand le voyage a un contenu, son
/// début : en entier s'il est court, coupé sinon. La toucher, ou la tirer vers
/// le haut, l'ouvre sur tout le contenu, les blocs les uns sous les autres : à
/// lire pour un lecteur, à composer pour son auteur ([editable]). Tirée, elle
/// reste à la hauteur où on la lâche, jusqu'à sa seule tête ; touchée, elle
/// passe d'ouverte à repliée et inversement.
class TripNotebookSheet extends ConsumerStatefulWidget {
  const TripNotebookSheet({
    super.key,
    required this.tripId,
    required this.editable,
    this.onRest,
  });

  /// La bande au-dessus des pages, où la spirale sort du papier.
  static const _rings = NotebookSpiralPainter.overhang;

  /// La tête du carnet sous la spirale : une bande de papier à saisir.
  static const _header = 36.0;

  /// Hauteur du carnet sans contenu, replié, au-dessus de la zone système du
  /// bas de l'écran.
  static const clearance = _rings + _header;

  final TripId tripId;
  final bool editable;

  /// La hauteur du carnet replié, au-dessus de la zone système du bas de
  /// l'écran : [clearance], plus le début du contenu une fois qu'on l'a.
  final ValueChanged<double>? onRest;

  @override
  ConsumerState<TripNotebookSheet> createState() => _TripNotebookSheetState();
}

class _TripNotebookSheetState extends ConsumerState<TripNotebookSheet> {
  /// Part de la hauteur disponible prise par le carnet ouvert : la carte
  /// reste visible au-dessus.
  static const _open = 0.85;

  /// Ce que le carnet replié montre de son contenu, au plus : une part de la
  /// hauteur disponible, et jamais plus que de quoi lire un titre et quelques
  /// lignes.
  static const _peekFactor = 0.2;
  static const _peekMax = 200.0;

  /// Blanc au-dessus et au-dessous du contenu.
  static const _contentTop = 8.0;
  static const _contentBottom = 24.0;

  final _controller = DraggableScrollableController();

  /// La hauteur du contenu, mesurée.
  double _content = 0;

  /// La hauteur du carnet replié, en part de la hauteur disponible : connue au
  /// build.
  double _rest = 0;

  /// Le carnet est replié, et que personne ne l'a tiré : il suit [_rest].
  bool _resting = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isOpen =>
      _controller.isAttached && _controller.size > (_rest + _open) / 2;

  void _toggle() {
    _resting = _isOpen;
    _moveTo(_resting ? _rest : _open);
  }

  void _moveTo(double size) => _controller.animateTo(
    size,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
  );

  /// La hauteur du carnet replié a changé (le contenu arrive, un bloc de plus
  /// ou de moins) : il la rejoint, sauf si on l'a ouvert ou tiré.
  void _setRest(double rest, double height) {
    if (rest == _rest) return;
    _rest = rest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || rest != _rest) return;
      widget.onRest?.call(height);
      if (_resting && _controller.isAttached && _controller.size != rest) {
        _moveTo(rest);
      }
    });
  }

  bool _onScroll(ScrollStartNotification n) {
    if (n.dragDetails != null) _resting = false;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hasContent =
        watchHasContent(
          ref,
          tripContainer(widget.tripId),
          editable: widget.editable,
        ) ??
        false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final closed =
            ((TripNotebookSheet.clearance + bottom) / constraints.maxHeight)
                .clamp(0.0, _open);
        final peek = hasContent && _content > 0
            ? min(
                _contentTop + _content + _contentBottom,
                min(constraints.maxHeight * _peekFactor, _peekMax),
              )
            : 0.0;
        _setRest(
          (closed + peek / constraints.maxHeight).clamp(0.0, _open),
          TripNotebookSheet.clearance + peek,
        );
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: NotificationListener<ScrollStartNotification>(
              onNotification: _onScroll,
              child: DraggableScrollableSheet(
                controller: _controller,
                initialChildSize: closed,
                minChildSize: closed,
                maxChildSize: _open,
                builder: (context, scroll) => _sheet(context, scroll, closed),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sheet(BuildContext context, ScrollController scroll, double closed) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(
          top: TripNotebookSheet._rings,
          child: Material(
            elevation: kSheetElevation,
            color: NotebookPaperPainter.paper,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(
              // Peint une fois : les pages qui défilent au-dessus ne le
              // redessinent pas.
              painter: NotebookPaperPainter(),
              isComplex: true,
              willChange: false,
              child: CustomScrollView(
                controller: scroll,
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _HeaderDelegate(onTap: _toggle),
                  ),
                  // Réduit à sa tête, le carnet ne montre rien d'autre : les
                  // pages n'apparaissent, et ne répondent, que tiré plus haut.
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      final size = _controller.isAttached
                          ? _controller.size
                          : closed;
                      final shown = ((size - closed) / 0.08).clamp(0.0, 1.0);
                      return SliverIgnorePointer(
                        ignoring: shown == 0,
                        sliver: SliverOpacity(
                          opacity: shown,
                          sliver: SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              24,
                              _contentTop,
                              16,
                              _contentBottom + bottom,
                            ),
                            sliver: SliverExtentReporter(
                              onExtent: (extent) =>
                                  setState(() => _content = extent),
                              sliver: ContentNotebook(
                                container: tripContainer(widget.tripId),
                                editable: widget.editable,
                                emptyHint: context.l10n.tripNoContentYet,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        // La spirale par-dessus tout : un décor, que le doigt traverse.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: TripNotebookSheet._rings * 2,
          child: IgnorePointer(
            child: CustomPaint(painter: NotebookSpiralPainter()),
          ),
        ),
      ],
    );
  }
}

/// La tête du carnet, qui reste en haut quand ses pages défilent : une
/// bande de papier sous la spirale, à toucher ou à tirer.
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({required this.onTap});

  final VoidCallback onTap;

  @override
  double get minExtent => TripNotebookSheet._header;

  @override
  double get maxExtent => TripNotebookSheet._header;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Semantics(
        button: true,
        label: context.l10n.notebookTitle,
        child: GestureDetector(
          key: const ValueKey('notebook_header'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          // Toute la hauteur annoncée.
          child: SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NotebookPaperPainter.paper,
                // Le bord de la page arrachable, sous la spirale.
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFF8C7B5E).withValues(alpha: 0.25),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  bool shouldRebuild(_HeaderDelegate old) => false;
}
