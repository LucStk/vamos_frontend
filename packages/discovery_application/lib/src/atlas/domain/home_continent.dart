import 'package:discovery_application/src/atlas/domain/territory.dart';

/// Les codes ISO 3166-1 alpha-2 par continent, nommés comme le serveur.
///
/// Le découpage est celui de Natural Earth et non le découpage usuel : la
/// Turquie, Chypre et le Caucase sont en Asie, l'Amérique centrale et les
/// Antilles en Amérique du Nord. À une exception près, que l'import pose
/// aussi : la **Russie est en Asie** et non en Europe comme chez Natural
/// Earth, sans quoi la planche d'Europe irait jusqu'au Pacifique.
///
/// Les territoires du grand large (Antarctique, îles de l'océan Indien) n'y
/// sont pas : Natural Earth les range sous « Seven seas (open ocean) », et
/// personne n'a sa locale réglée là.
const _codesByContinent = <String, List<String>>{
  'Europe': [
    'AD', 'AL', 'AT', 'AX', 'BA', 'BE', 'BG', 'BY', 'CH', 'CZ', //
    'DE', 'DK', 'EE', 'ES', 'FI', 'FO', 'FR', 'GB', 'GG', 'GI', //
    'GR', 'HR', 'HU', 'IE', 'IM', 'IS', 'IT', 'JE', 'LI', 'LT', //
    'LU', 'LV', 'MC', 'MD', 'ME', 'MK', 'MT', 'NL', 'NO', 'PL', //
    'PT', 'RO', 'RS', 'SE', 'SI', 'SJ', 'SK', 'SM', 'UA', 'VA', //
    'XK',
  ],
  'Asie': [
    // La Russie d'abord, parce qu'elle est l'exception : `CONTINENT_BY_KEY`,
    // côté import, l'y range aussi.
    'RU',
    'AE', 'AF', 'AM', 'AZ', 'BD', 'BH', 'BN', 'BT', 'CN', 'CY', //
    'GE', 'HK', 'ID', 'IL', 'IN', 'IQ', 'IR', 'JO', 'JP', 'KG', //
    'KH', 'KP', 'KR', 'KW', 'KZ', 'LA', 'LB', 'LK', 'MM', 'MN', //
    'MO', 'MV', 'MY', 'NP', 'OM', 'PH', 'PK', 'PS', 'QA', 'SA', //
    'SG', 'SY', 'TH', 'TJ', 'TL', 'TM', 'TR', 'TW', 'UZ', 'VN', //
    'YE',
  ],
  'Afrique': [
    'AO', 'BF', 'BI', 'BJ', 'BW', 'CD', 'CF', 'CG', 'CI', 'CM', //
    'CV', 'DJ', 'DZ', 'EG', 'EH', 'ER', 'ET', 'GA', 'GH', 'GM', //
    'GN', 'GQ', 'GW', 'KE', 'KM', 'LR', 'LS', 'LY', 'MA', 'MG', //
    'ML', 'MR', 'MU', 'MW', 'MZ', 'NA', 'NE', 'NG', 'RE', 'RW', //
    'SC', 'SD', 'SH', 'SL', 'SN', 'SO', 'SS', 'ST', 'SZ', 'TD', //
    'TG', 'TN', 'TZ', 'UG', 'YT', 'ZA', 'ZM', 'ZW',
  ],
  'Amérique du Nord': [
    'AG', 'AI', 'AW', 'BB', 'BL', 'BM', 'BQ', 'BS', 'BZ', 'CA', //
    'CR', 'CU', 'CW', 'DM', 'DO', 'GD', 'GL', 'GP', 'GT', 'HN', //
    'HT', 'JM', 'KN', 'KY', 'LC', 'MF', 'MQ', 'MS', 'MX', 'NI', //
    'PA', 'PM', 'PR', 'SV', 'SX', 'TC', 'TT', 'US', 'VC', 'VG', //
    'VI',
  ],
  'Amérique du Sud': [
    'AR', 'BO', 'BR', 'CL', 'CO', 'EC', 'FK', 'GF', 'GY', 'PE', //
    'PY', 'SR', 'UY', 'VE',
  ],
  'Océanie': [
    'AS', 'AU', 'CK', 'FJ', 'FM', 'GU', 'KI', 'MH', 'MP', 'NC', //
    'NF', 'NR', 'NU', 'NZ', 'PF', 'PG', 'PN', 'PW', 'SB', 'TK', //
    'TO', 'TV', 'VU', 'WF', 'WS',
  ],
};

/// La table retournée : un code, un continent. Construite à la première
/// lecture, une fois pour toutes.
final _continentByCode = <String, String>{
  for (final entry in _codesByContinent.entries)
    for (final code in entry.value) code: entry.key,
};

/// Le nom du continent de [countryCode] (ISO 3166-1 alpha-2), ou `null` si ce
/// code est inconnu de la table.
String? continentNameOfCountry(String? countryCode) =>
    countryCode == null ? null : _continentByCode[countryCode.toUpperCase()];

/// Où poser l'Atlas à sa première ouverture : le continent de l'utilisateur,
/// cherché parmi les enfants de la planche du monde.
///
/// Le monde en Mercator ne dit rien à personne — on y cherche son continent
/// avant de commencer. Le pays vient de la locale de l'appareil : c'est
/// gratuit, instantané, hors ligne, et sans demander la position.
///
/// **Le rapprochement se fait par le nom**, et c'est le point fragile : les
/// continents sont fabriqués à l'import, qui les nomme en français par sa
/// table `CONTINENT_NAMES_FR`. C'est elle que suit [_codesByContinent], et
/// elle qu'il faudra suivre si l'import change de source ou de langue.
///
/// `null` quand le code est inconnu, ou quand l'import n'a pas fabriqué de
/// continents : l'Atlas s'ouvre alors sur le monde, comme avant. Une table
/// périmée dégrade, elle ne casse pas.
Territory? homeContinent(AtlasPlate world, String? countryCode) {
  final name = continentNameOfCountry(countryCode)?.toLowerCase();
  if (name == null) return null;
  for (final child in world.children) {
    if (child.level == TerritoryLevel.continent &&
        child.name.toLowerCase() == name) {
      return child;
    }
  }
  return null;
}
