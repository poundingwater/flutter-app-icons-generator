// Property: pbxproj parse then serialize is the identity, and applying any
// mutation twice gives the same text as applying it once.
import 'dart:io';

import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_file.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_object.dart';
import 'package:flutter_app_icons_generator/src/shared/xcode/pbxproj_serializer.dart';
import 'package:glados/glados.dart';

final _fixtures = [
  for (final platform in ['ios', 'macos'])
    for (final f in Directory('test/fixtures/variants/$platform').listSync())
      if (f.path.endsWith('.pbxproj')) f.path,
]..sort();

/// A random mutation: fixture, operation kind and a seed for the details.
class _Case {
  _Case(this.fixture, this.op, this.seed);
  final int fixture;
  final int op;
  final int seed;
  @override
  String toString() => '${_fixtures[fixture]} op=$op seed=$seed';
}

extension _Gen on Any {
  Generator<_Case> get mutationCase => simple(
    generate: (random, size) => _Case(
      random.nextInt(_fixtures.length),
      random.nextInt(5),
      random.nextInt(1 << 30),
    ),
    shrink: (c) sync* {
      if (c.seed != 0) yield _Case(c.fixture, c.op, 0);
    },
  );
}

String _text(PbxprojFile f) => const PbxprojSerializer().serialize(f.document);

String _hexId(Random r) => List.generate(
  24,
  (_) => r.nextInt(16).toRadixString(16),
).join().toUpperCase();

/// Builds a mutation on [file] whose targets are fixed up front by ID.
void Function() _mutation(PbxprojFile file, _Case c) {
  final r = Random(c.seed);
  final objects = file.document.objects.values.toList();
  final pick = objects[r.nextInt(objects.length)];
  final id = _hexId(r);
  const weird = ['a b', r'q"uote', r'back\slash', 'multi\nline', '', 'a//b'];
  final text = weird[r.nextInt(weird.length)];
  PbxObject? live() => file.objectById(pick.id);
  final withFiles = objects.where((o) => o.fields['files'] is PbxArray);
  final holder = withFiles.isEmpty
      ? null
      : withFiles.elementAt(r.nextInt(withFiles.length));
  switch (c.op) {
    case 0:
      final isa = [
        'PBXBuildFile',
        'PBXGroup',
        'PBXAggregateTarget',
      ][r.nextInt(3)];
      return () => file.addObject(id: id, isa: isa, fields: {'name': text});
    case 1:
      return () => live().let(file.removeObject);
    case 2:
      return () {
        final h = holder == null ? null : file.objectById(holder.id);
        if (h != null) file.addToArrayField(h, 'files', id, comment: 'c');
      };
    case 3:
      final items = holder?.fields['files'];
      final victim = items is PbxArray && items.items.isNotEmpty
          ? (items.items.first as PbxString).value
          : id;
      return () {
        final h = holder == null ? null : file.objectById(holder.id);
        if (h != null) file.removeFromArrayField(h, 'files', victim);
      };
    default:
      return () {
        final o = live();
        if (o != null) file.setField(o, 'name', text);
      };
  }
}

extension _Let<T> on T? {
  void let(void Function(T) f) {
    final v = this;
    if (v != null) f(v);
  }
}

void main() {
  Glados(any.mutationCase, ExploreConfig(numRuns: 150)).test(
    'parse then serialize is the identity, before and after a mutation',
    (c) {
      final source = File(_fixtures[c.fixture]).readAsStringSync();
      final file = PbxprojFile.parse(source);
      expect(_text(file), source);
      _mutation(file, c)();
      final mutated = _text(file);
      expect(_text(PbxprojFile.parse(mutated)), mutated);
    },
  );

  Glados(any.mutationCase, ExploreConfig(numRuns: 150)).test(
    'applying any mutation twice equals applying it once',
    (c) {
      final source = File(_fixtures[c.fixture]).readAsStringSync();
      final file = PbxprojFile.parse(source);
      final apply = _mutation(file, c);
      apply();
      final once = _text(file);
      apply();
      expect(_text(file), once);
    },
  );
}
