/// Płeć gracza. W grze gracz jest zawsze K lub M (bez "any").
enum Gender {
  female,
  male;

  /// Parsuje wartość z JSON / zapisaną w stanie (`female` | `male`).
  static Gender fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'female':
        return Gender.female;
      case 'male':
        return Gender.male;
      default:
        throw FormatException('Nieznana płeć: "$value"');
    }
  }

  /// Wartość do zapisu (np. w shared_preferences).
  String get asString => name;
}

/// Filtr płci na zadaniu: dowolna / męska / żeńska.
enum GenderFilter {
  any,
  male,
  female;

  static GenderFilter fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'any':
        return GenderFilter.any;
      case 'male':
        return GenderFilter.male;
      case 'female':
        return GenderFilter.female;
      default:
        throw FormatException('Nieznany filtr płci: "$value"');
    }
  }

  /// Czy dana konkretna płeć spełnia ten filtr.
  bool accepts(Gender gender) {
    switch (this) {
      case GenderFilter.any:
        return true;
      case GenderFilter.male:
        return gender == Gender.male;
      case GenderFilter.female:
        return gender == Gender.female;
    }
  }
}

/// Wymóg co do pary aktor–partner: dowolna / ta sama płeć / różne płcie.
enum Pairing {
  any,
  same,
  different;

  static Pairing fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'any':
        return Pairing.any;
      case 'same':
        return Pairing.same;
      case 'different':
        return Pairing.different;
      default:
        throw FormatException('Nieznany pairing: "$value"');
    }
  }

  /// Czy konfiguracja płci aktora i partnera spełnia ten wymóg.
  bool accepts({required Gender actor, required Gender target}) {
    switch (this) {
      case Pairing.any:
        return true;
      case Pairing.same:
        return actor == target;
      case Pairing.different:
        return actor != target;
    }
  }
}
