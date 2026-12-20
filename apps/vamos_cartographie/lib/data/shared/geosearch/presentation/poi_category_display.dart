import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// L'apparence d'une catégorie de points d'intérêt : widgets ET carte.
///
/// `icon` et `svgPath` représentent la MÊME icône (Material Icons, grille
/// 24 x 24, tracé tiré de la police) : quand tu changes l'une, change l'autre.
typedef PoiCategoryStyle = ({IconData icon, String svgPath, Color color});

extension PoiCategoryDisplay on PoiCategory {
  String label(AppLocalizations l10n) => switch (this) {
    PoiCategory.eau => l10n.poiEau,
    PoiCategory.camping => l10n.poiCamping,
    PoiCategory.abri => l10n.poiAbri,
    PoiCategory.hebergement => l10n.poiHebergement,
    PoiCategory.ravitaillement => l10n.poiRavitaillement,
    PoiCategory.restauration => l10n.poiRestauration,
    PoiCategory.velo => l10n.poiVelo,
    PoiCategory.toilettes => l10n.poiToilettes,
    PoiCategory.pointDeVue => l10n.poiPointDeVue,
    PoiCategory.gare => l10n.poiGare,
  };

  PoiCategoryStyle get display => switch (this) {
    PoiCategory.eau => (
      icon: Icons.water_drop,
      svgPath:
          'M12 2.02C6.66 6.56 3.98 10.5 3.98 13.78C3.98 18.8 7.78 21.98 12 21.98C16.22 21.98 20.02 18.8 20.02 13.78C20.02 10.5 17.34 6.56 12 2.02ZM7.83 14.02C8.2 14.02 8.48 14.25 8.58 14.62C9 16.83 10.83 17.58 12.19 17.48C12.66 17.48 12.98 17.81 12.98 18.23C12.98 18.66 12.7 18.98 12.28 18.98C10.17 19.12 7.64 17.91 7.08 14.86C7.03 14.44 7.36 14.02 7.83 14.02Z',
      color: const Color(0xFF0288D1),
    ),
    PoiCategory.camping => (
      icon: Icons.festival,
      svgPath:
          'M12.98 5.72V3.98H15.98L15 2.53L15.98 0.98H11.02V5.72L2.02 12V21.98H9V17.02L12.05 15L15 17.02V21.98H21.98V12L12.98 5.72Z',
      color: const Color(0xFF2E7D32),
    ),
    PoiCategory.abri => (
      icon: Icons.cabin,
      svgPath:
          'M9.98 0.98C9.98 2.67 8.67 3.98 6.98 3.98C6.47 3.98 6 4.45 6 5.02H3.98C3.98 3.33 5.34 2.02 6.98 2.02C7.55 2.02 8.02 1.55 8.02 0.98H9.98ZM12 3 6 7.59V6H3.98V9.09L0.98 11.39L2.2 12.98L3.98 11.62V21H20.02V11.62L21.8 12.98L23.02 11.39L12 3ZM13.92 6.98H10.03L12 5.53L13.92 6.98ZM7.45 9H16.55L18 10.08V11.02H6V10.08L7.45 9ZM18 12.98V15H6V12.98H18ZM6 18.98V17.02H18V18.98H6Z',
      color: const Color(0xFF795548),
    ),
    PoiCategory.hebergement => (
      icon: Icons.hotel,
      svgPath:
          'M6.98 12.98C8.67 12.98 9.98 11.67 9.98 9.98C9.98 8.34 8.67 6.98 6.98 6.98C5.34 6.98 3.98 8.34 3.98 9.98C3.98 11.67 5.34 12.98 6.98 12.98ZM18.98 6.98H11.02V14.02H3V5.02H0.98V20.02H3V17.02H21V20.02H23.02V11.02C23.02 8.81 21.19 6.98 18.98 6.98Z',
      color: const Color(0xFF3949AB),
    ),
    PoiCategory.ravitaillement => (
      icon: Icons.shopping_basket,
      svgPath:
          'M17.2 9 12.84 2.44C12.66 2.16 12.33 2.02 12 2.02C11.67 2.02 11.34 2.16 11.16 2.44L6.8 9H2.02C1.45 9 0.98 9.47 0.98 9.98C0.98 10.08 1.03 10.17 1.03 10.27L3.56 19.55C3.8 20.39 4.59 21 5.48 21H18.52C19.41 21 20.2 20.39 20.44 19.55L22.97 10.27L23.02 9.98C23.02 9.47 22.55 9 21.98 9H17.2ZM9 9 12 4.59 15 9H9ZM12 17.02C10.92 17.02 9.98 16.08 9.98 15C9.98 13.92 10.92 12.98 12 12.98C13.08 12.98 14.02 13.92 14.02 15C14.02 16.08 13.08 17.02 12 17.02Z',
      color: const Color(0xFF009688),
    ),
    PoiCategory.restauration => (
      icon: Icons.restaurant,
      svgPath:
          'M11.02 9H9V2.02H6.98V9H5.02V2.02H3V9C3 11.11 4.64 12.84 6.75 12.98V21.98H9.23V12.98C11.34 12.84 12.98 11.11 12.98 9V2.02H11.02V9ZM15.98 6V14.02H18.52V21.98H21V2.02C18.23 2.02 15.98 4.22 15.98 6Z',
      color: const Color(0xFFEF6C00),
    ),
    PoiCategory.velo => (
      icon: Icons.pedal_bike,
      svgPath:
          'M18.19 9.98 16.5 5.3C16.17 4.55 15.42 3.98 14.58 3.98H12V6H14.58L16.08 9.98H11.25L10.88 9H12V6.98H6.98V9H8.77L10.55 14.02H9.89C9.47 11.77 7.59 10.12 5.25 10.03C2.44 9.89 0 12.19 0 15C0 17.81 2.2 20.02 5.02 20.02C7.45 20.02 9.47 18.33 9.89 15.98H14.11C14.53 18.23 16.41 19.88 18.75 19.97C21.56 20.11 24 17.81 24 15C24 12.19 21.8 9.98 18.98 9.98H18.19ZM7.83 15.98C7.41 17.16 6.33 18 5.02 18C3.33 18 2.02 16.69 2.02 15C2.02 13.31 3.33 12 5.02 12C6.33 12 7.41 12.84 7.83 14.02H5.02V15.98H7.83ZM14.11 14.02H12.7L11.95 12H15C14.58 12.56 14.25 13.27 14.11 14.02ZM18.98 18C17.3 18 15.98 16.69 15.98 15C15.98 14.06 16.41 13.27 17.06 12.7L18 15.38L19.88 14.67L18.94 12C18.94 12 18.98 12 19.03 12C20.67 12 22.03 13.31 22.03 15C22.03 16.69 20.67 18 18.98 18Z',
      color: const Color(0xFF6A1B9A),
    ),
    PoiCategory.toilettes => (
      icon: Icons.wc,
      svgPath:
          'M5.48 21.98V14.48H3.98V9C3.98 7.92 4.92 6.98 6 6.98H9C10.08 6.98 11.02 7.92 11.02 9V14.48H9.52V21.98H5.48ZM18 21.98V15.98H21L18.47 8.39C18.19 7.55 17.44 6.98 16.55 6.98H16.45C15.56 6.98 14.81 7.55 14.53 8.39L12 15.98H15V21.98H18ZM7.5 6C8.62 6 9.52 5.11 9.52 3.98C9.52 2.91 8.62 2.02 7.5 2.02C6.38 2.02 5.48 2.91 5.48 3.98C5.48 5.11 6.38 6 7.5 6ZM16.5 6C17.62 6 18.52 5.11 18.52 3.98C18.52 2.91 17.62 2.02 16.5 2.02C15.38 2.02 14.48 2.91 14.48 3.98C14.48 5.11 15.38 6 16.5 6Z',
      color: const Color(0xFF00838F),
    ),
    PoiCategory.pointDeVue => (
      icon: Icons.landscape,
      svgPath:
          'M14.02 6 10.27 11.02 13.08 14.81 11.48 15.98C9.8 13.73 6.98 9.98 6.98 9.98L0.98 18H23.02L14.02 6Z',
      color: const Color(0xFFC2185B),
    ),
    PoiCategory.gare => (
      icon: Icons.train,
      svgPath:
          'M12 2.02C8.02 2.02 3.98 2.48 3.98 6V15.52C3.98 17.44 5.58 18.98 7.5 18.98L6 20.48V21H8.25L10.22 18.98H14.02L15.98 21H18V20.48L16.5 18.98C18.42 18.98 20.02 17.44 20.02 15.52V6C20.02 2.48 16.41 2.02 12 2.02ZM7.5 17.02C6.66 17.02 6 16.31 6 15.52C6 14.67 6.66 14.02 7.5 14.02C8.34 14.02 9 14.67 9 15.52C9 16.31 8.34 17.02 7.5 17.02ZM11.02 9.98H6V6H11.02V9.98ZM12.98 9.98V6H18V9.98H12.98ZM16.5 17.02C15.66 17.02 15 16.31 15 15.52C15 14.67 15.66 14.02 16.5 14.02C17.34 14.02 18 14.67 18 15.52C18 16.31 17.34 17.02 16.5 17.02Z',
      color: const Color(0xFF37474F),
    ),
  };
}
