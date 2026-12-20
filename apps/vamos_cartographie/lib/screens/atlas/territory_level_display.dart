import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:discovery_application/discovery_application.dart';

/// Comment nommer une échelle à l'écran.
///
/// Les libellés français sont ceux de la France : un
/// territoire de niveau [TerritoryLevel.region] est une région ici, un état
/// aux États-Unis, un Land en Allemagne. Le mot est donc indicatif — c'est le
/// nom du territoire et celui de son parent qui disent vraiment où l'on est.
extension TerritoryLevelDisplay on TerritoryLevel {
  String label(AppLocalizations l10n) => switch (this) {
    TerritoryLevel.world => l10n.territoryWorld,
    TerritoryLevel.continent => l10n.territoryContinent,
    TerritoryLevel.country => l10n.territoryCountry,
    TerritoryLevel.region => l10n.territoryRegion,
    TerritoryLevel.subregion => l10n.territorySubregion,
    TerritoryLevel.locality => l10n.territoryLocality,
  };
}
