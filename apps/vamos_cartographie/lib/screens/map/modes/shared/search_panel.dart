import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/place_search_notifier.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/place_search_result.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_suggestions.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_search_providers.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/back/back_scope.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// La recherche en surcouche, en haut de l'écran : un champ et, dessous, un
/// panneau déroulant. Tant que rien n'est tapé, il propose les dernières
/// recherches et ce que la carte peut montrer ([SearchSuggestions]) ; ensuite,
/// les lieux et les personnes trouvés, sans avoir à choisir entre les deux.
///
/// À afficher dans un `OverlayPortal`. [onPlaceSelected] est appelé quand on
/// choisit un lieu (c'est là que la carte doit être recadrée) ; [onClose]
/// referme la surcouche. Choisir une personne ouvre son profil.
///
/// Avec [onCategorySelected], la saisie propose aussi les catégories de
/// points d'intérêt qu'elle commence à nommer (eau, camping...).
///
/// Le retour (Android, Échap) referme la recherche avant de faire autre chose.
class SearchPanel extends ConsumerStatefulWidget {
  const SearchPanel({
    super.key,
    required this.origin,
    required this.onPlaceSelected,
    required this.onClose,
    this.onCategorySelected,
    this.onTripsSelected,
  });

  /// Plafond pour les grands écrans : sur téléphone, c'est la largeur
  /// disponible (écran moins les marges) qui gagne.
  static const maxWidth = 480.0;

  /// Marges et hauteur du champ, partagées avec la barre d'Explorer qu'il
  /// recouvre.
  static const margin = EdgeInsets.fromLTRB(16, 8, 16, 0);
  static const fieldHeight = 48.0;

  final SearchOrigin origin;
  final ValueChanged<PlaceResult> onPlaceSelected;
  final VoidCallback onClose;
  final ValueChanged<PoiCategory>? onCategorySelected;

  /// Montrer les voyages des utilisateurs sur la carte.
  final VoidCallback? onTripsSelected;

  @override
  ConsumerState<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends ConsumerState<SearchPanel> {
  final _text = TextEditingController();
  BackInterceptors? _back;

  @override
  void initState() {
    super.initState();
    final onClose = widget.onClose;
    // Après le frame : `set` notifie le `BackScope`, et le registre se cherche
    // dans un arbre déjà monté.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final back = _back = BackScope.interceptorsOf(context);
      back?.set(this, onClose);
    });
  }

  @override
  void dispose() {
    final back = _back;
    // Même raison : l'arbre est verrouillé pendant dispose.
    WidgetsBinding.instance.addPostFrameCallback((_) => back?.set(this, null));
    _text.dispose();
    super.dispose();
  }

  void _search() {
    ref
        .read(placeSearchProvider.notifier)
        .onQueryChanged(_text.text, origin: widget.origin);
    // Une seule lettre commence le nom de trop de gens, et ne cherche encore
    // aucun lieu.
    final name = _text.text.trim();
    ref
        .read(userSearchProvider.notifier)
        .onQueryChanged(name.length < 2 ? '' : name);
  }

  void _reset() {
    _text.clear();
    _search();
  }

  void _openUser(UserProfile user) {
    UserProfileRoute(user.id.value).push(context);
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ModalBarrier(color: Colors.black26, onDismiss: widget.onClose),
          SafeArea(
            child: Padding(
              // Le clavier ne doit pas cacher la liste.
              padding: SearchPanel.margin.copyWith(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Align(
                // En haut, centrée : le champ est près de la loupe qui l'a
                // ouvert, et la liste des résultats descend sous lui.
                alignment: Alignment.topCenter,
                child: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    width: math.min(SearchPanel.maxWidth, constraints.maxWidth),
                    child: _unfold(_content()),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Apparition : le panneau grandit légèrement depuis le haut.
  Widget _unfold(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale: 0.95 + 0.05 * t,
          alignment: Alignment.topCenter,
          child: child,
        ),
      ),
      child: child,
    );
  }

  Widget _content() {
    final places = ref.watch(placeSearchProvider);
    final people = ref.watch(userSearchProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(),
        // Flexible : sur un écran bas, la liste se réduit plutôt que de
        // déborder.
        Flexible(
          child: ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, value, _) => value.text.trim().isEmpty
                ? SearchSuggestions(
                    onPlaceSelected: widget.onPlaceSelected,
                    onTripsSelected: widget.onTripsSelected,
                    onCategorySelected: widget.onCategorySelected,
                  )
                : Results(
                    state: places,
                    onSelected: widget.onPlaceSelected,
                    // Proposées sans attendre le serveur : à chaque lettre.
                    categories: widget.onCategorySelected == null
                        ? const []
                        : PoiCategory.matching(value.text),
                    onCategorySelected: widget.onCategorySelected,
                    people: people,
                    onPersonSelected: _openUser,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _field() {
    return Material(
      elevation: 4,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: SearchPanel.fieldHeight,
        child: Row(
          children: [
            IconButton(
              tooltip: context.l10n.commonBack,
              icon: const Icon(Icons.arrow_back),
              onPressed: widget.onClose,
            ),
            Expanded(
              child: TextField(
                controller: _text,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (_) => _search(),
                // Le cadre est celui de la barre.
                decoration: InputDecoration.collapsed(
                  hintText: context.l10n.placeSearchHint,
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _text,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox(width: 12)
                  : IconButton(
                      tooltip: context.l10n.commonClear,
                      icon: const Icon(Icons.close),
                      onPressed: _reset,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
