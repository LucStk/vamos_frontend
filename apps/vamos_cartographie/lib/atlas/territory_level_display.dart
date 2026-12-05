import 'package:trip_application/trip_application.dart';

/// Comment nommer une échelle à l'écran.
///
/// Les libellés sont les noms français, qui ne valent qu'en France : un
/// territoire de niveau [TerritoryLevel.region] est une région ici, un état
/// aux États-Unis, un Land en Allemagne. Le mot est donc indicatif — c'est le
/// nom du territoire et celui de son parent qui disent vraiment où l'on est.
extension TerritoryLevelDisplay on TerritoryLevel {
  String get label => switch (this) {
    TerritoryLevel.world => 'Monde',
    TerritoryLevel.continent => 'Continent',
    TerritoryLevel.country => 'Pays',
    TerritoryLevel.region => 'Région',
    TerritoryLevel.subregion => 'Département',
    TerritoryLevel.locality => 'Commune',
  };
}
