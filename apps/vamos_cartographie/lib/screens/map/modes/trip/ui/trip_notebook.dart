import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';
import 'package:vamos_cartographie/screens/shared/content/content_carousel_picker.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/views/notebook_paper.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le carnet du voyage : une feuille posée en bas de l'écran, sa spirale en
/// haut. Repliée, on n'en voit que la tête. La toucher, ou la tirer vers le
/// haut, l'ouvre sur le contenu du voyage, les blocs les uns sous les autres :
/// à lire pour un lecteur, à composer pour son auteur ([editable]). Tirée,
/// elle reste à la hauteur où on la lâche ; touchée, elle passe d'ouverte à
/// repliée et inversement.
class TripNotebookSheet extends StatefulWidget {
  const TripNotebookSheet({
    super.key,
    required this.tripId,
    required this.editable,
  });

  /// La bande au-dessus des pages, où la spirale sort du papier.
  static const _rings = NotebookSpiralPainter.overhang;

  /// La tête du carnet sous la spirale : une bande de papier à saisir.
  static const _header = 36.0;

  /// Hauteur à laisser libre au-dessus de la zone système du bas de l'écran :
  /// le carnet replié.
  static const clearance = _rings + _header;

  final TripId tripId;
  final bool editable;

  @override
  State<TripNotebookSheet> createState() => _TripNotebookSheetState();
}

class _TripNotebookSheetState extends State<TripNotebookSheet> {
  /// Part de la hauteur disponible prise par le carnet ouvert : la carte
  /// reste visible au-dessus.
  static const _open = 0.85;

  final _controller = DraggableScrollableController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isOpen(double closed) =>
      _controller.isAttached && _controller.size > (closed + _open) / 2;

  void _toggle(double closed) => _controller.animateTo(
    _isOpen(closed) ? closed : _open,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final closed =
            ((TripNotebookSheet.clearance + bottom) / constraints.maxHeight)
                .clamp(0.0, _open);
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: DraggableScrollableSheet(
              controller: _controller,
              initialChildSize: closed,
              minChildSize: closed,
              maxChildSize: _open,
              builder: (context, scroll) => _sheet(context, scroll, closed),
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
                    delegate: _HeaderDelegate(onTap: () => _toggle(closed)),
                  ),
                  // Replié, le carnet ne montre que sa tête : les pages
                  // n'apparaissent, et ne répondent, qu'à son ouverture.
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
                              8,
                              16,
                              24 + bottom,
                            ),
                            sliver: ContentNotebook(
                              container: tripContainer(widget.tripId),
                              editable: widget.editable,
                              emptyHint: context.l10n.tripNoContentYet,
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
