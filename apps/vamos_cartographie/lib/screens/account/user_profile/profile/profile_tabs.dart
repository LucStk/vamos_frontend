import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

enum ProfileTab {
  trips,
  favorites,
  following,
  followers;

  String label(AppLocalizations l10n) => switch (this) {
    trips => l10n.tripLibraryTitle,
    favorites => l10n.favorites,
    following => l10n.following,
    followers => l10n.followers,
  };
}

/// Onglets du profil.
///
/// On n'utilise volontairement pas `TabBarView` : il exige une hauteur bornée
/// et pose problème dans une page qui scrolle. Ici, seul le contenu de
/// l'onglet sélectionné est construit (donc ses providers ne sont lus qu'à
/// ce moment-là).
///
/// La liste `tabs` doit rester stable pour une même instance du widget.
class ProfileTabs extends StatefulWidget {
  const ProfileTabs({
    super.key,
    required this.tabs,
    required this.contentBuilder,
    this.minContentHeight = 0,
  }) : assert(tabs.length > 0);

  final List<ProfileTab> tabs;
  final Widget Function(BuildContext context, ProfileTab tab) contentBuilder;

  /// Hauteur minimale de la zone de contenu. Garde la hauteur totale de la
  /// page stable quand on passe d'un onglet long à un onglet court (ou vide),
  /// pour que le contenu au-dessus ne saute pas.
  final double minContentHeight;

  @override
  State<ProfileTabs> createState() => _ProfileTabsState();
}

class _ProfileTabsState extends State<ProfileTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: widget.tabs.length, vsync: this)
      ..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_controller.index != _index) {
      setState(() => _index = _controller.index);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tabs[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [for (final t in widget.tabs) Tab(text: t.label(context.l10n))],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: widget.minContentHeight),
          child: KeyedSubtree(
            key: ValueKey(tab),
            child: widget.contentBuilder(context, tab),
          ),
        ),
      ],
    );
  }
}
