/// Poziom intensywności gry. Oś = "temperatura", nie numer randki.
enum Level {
  warmup,
  hot,
  wild;

  static Level fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'warmup':
        return Level.warmup;
      case 'hot':
        return Level.hot;
      case 'wild':
        return Level.wild;
      default:
        throw FormatException('Nieznany poziom: "$value"');
    }
  }

  /// Nazwa pliku JSON z treścią dla tego poziomu (bez ścieżki i rozszerzenia).
  String get assetName => name;
}
