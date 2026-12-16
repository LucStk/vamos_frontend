/// Comment la couleur d'un pixel encode l'altitude.
enum ElevationEncoding {
  /// Tuiles « Terrarium » (AWS Terrain Tiles, Mapzen) :
  /// `h = R × 256 + G + B / 256 − 32768`, au centimètre près ou presque.
  terrarium,

  /// Tuiles « Terrain-RGB » (Mapbox, MapTiler, `rio-rgbify`) :
  /// `h = −10000 + (R × 65536 + G × 256 + B) × 0,1`, au décimètre.
  terrainRgb;

  /// L'altitude, en mètres, d'un pixel de couleur ([r], [g], [b]).
  double decode(int r, int g, int b) => switch (this) {
    terrarium => r * 256.0 + g + b / 256.0 - 32768.0,
    terrainRgb => -10000.0 + (r * 65536 + g * 256 + b) * 0.1,
  };

  /// `terrarium` ou `terrain-rgb` (le nom dans la configuration), null si
  /// inconnu.
  static ElevationEncoding? parse(String name) =>
      switch (name.trim().toLowerCase()) {
        'terrarium' => terrarium,
        'terrain-rgb' || 'terrainrgb' || 'mapbox' => terrainRgb,
        _ => null,
      };
}
