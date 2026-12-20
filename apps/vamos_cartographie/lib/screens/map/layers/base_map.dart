import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

part 'base_map.g.dart';

/// Les fonds de carte qu'on peut choisir, chacun un style de
/// `assets/map/styles/`.
///
/// [preview] reprend quelques couleurs du style pour dessiner sa vignette
/// (voir `MapStyleButton`). Elles sont recopiées du JSON, et non lues dedans :
/// la vignette doit s'afficher sans attendre le chargement du style. À tenir
/// à jour si on change les couleurs du style.
enum BaseMap {
  pastel(
    file: 'vamos.json',
    preview: BaseMapPreview(
      background: Color(0xFFF5F3ED),
      park: Color(0xFFDDEBD9),
      water: Color(0xFFC9DFE9),
      minorRoad: Color(0xFFCBC8C0),
      majorRoad: Color(0xFFF3CFA8),
    ),
  ),
  night(
    file: 'night.json',
    preview: BaseMapPreview(
      background: Color(0xFF1B1F27),
      park: Color(0xFF20302A),
      water: Color(0xFF0F2233),
      minorRoad: Color(0xFF2E333D),
      majorRoad: Color(0xFF5A4A35),
    ),
  ),

  /// Les images d'Esri (World Imagery), avec par-dessus les noms de lieux et
  /// de rues, et les réseaux à mettre en avant.
  satellite(
    file: 'satellite.json',
    preview: BaseMapPreview(
      background: Color(0xFF55604A),
      park: Color(0xFF3E5236),
      water: Color(0xFF223A48),
      minorRoad: Color(0xFF8C887C),
      majorRoad: Color(0xFFC2BAA6),
    ),
  );

  const BaseMap({
    required this.file,
    required this.preview,
  });

  String label(AppLocalizations l10n) => switch (this) {
    pastel => l10n.baseMapPastel,
    night => l10n.baseMapNight,
    satellite => l10n.baseMapSatellite,
  };

  /// Nom du fichier dans `assets/map/styles/`.
  final String file;

  final BaseMapPreview preview;
}

/// Les couleurs d'un fond, pour sa vignette.
final class BaseMapPreview {
  const BaseMapPreview({
    required this.background,
    required this.park,
    required this.water,
    required this.minorRoad,
    required this.majorRoad,
  });

  final Color background, park, water, minorRoad, majorRoad;
}

/// Le fond de carte choisi, gardé sur l'appareil (`shared_preferences`) comme
/// les onglets du panneau de compte : une commodité locale.
///
/// Asynchrone pour que le style ne soit chargé qu'une fois, le bon : un état
/// par défaut posé avant la lecture du disque chargerait d'abord le pastel,
/// puis la nuit.
@Riverpod(keepAlive: true)
class SelectedBaseMap extends _$SelectedBaseMap {
  static const _key = 'base_map';

  @override
  Future<BaseMap> build() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return BaseMap.values.firstWhere(
      (b) => b.name == saved,
      orElse: () => BaseMap.pastel,
    );
  }

  Future<void> select(BaseMap base) async {
    state = AsyncData(base);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, base.name);
  }
}
