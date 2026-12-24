import 'dart:math';

/// Generates 24-character uppercase hex object IDs.
class PbxprojIdGenerator {
  /// Creates a generator. Pass a seeded [random] for reproducible IDs.
  PbxprojIdGenerator([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  /// Returns an ID for which [isTaken] is false.
  String generate(bool Function(String id) isTaken) {
    while (true) {
      final id = [
        for (var i = 0; i < 24; i++) _random.nextInt(16).toRadixString(16),
      ].join().toUpperCase();
      if (!isTaken(id)) return id;
    }
  }
}
