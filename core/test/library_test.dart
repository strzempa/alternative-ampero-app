import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

void main() {
  final catalog = AmperoCatalog.load('test/fixtures/mini_catalog.json');
  final library = RecipeLibrary.loadDirectory('../library/recipes');

  test('the library loads', () {
    expect(library.recipes, isNotEmpty);
  });

  test('every recipe matches the catalog', () {
    for (final r in library.recipes) {
      expect(r.validate(catalog), isEmpty, reason: r.id);
    }
  });

  test('every player recipe has sources and a confidence note', () {
    for (final r in library.recipes.where((r) => r.kind == 'player')) {
      expect((r.json['sources'] as List).length, greaterThanOrEqualTo(1), reason: r.id);
      expect(r.confidence, isNotEmpty, reason: r.id);
      expect(['draft', 'tested'], contains(r.status), reason: r.id);
    }
  });

  test('search by alias and instrument', () {
    expect(library.search(query: 'motörhead').map((r) => r.id), contains('lemmy-motorhead-superbass'));
    expect(library.search(instrument: 'guitar').every((r) => r.instrument == 'guitar'), isTrue);
  });

  test('validation catches a wrong parameter and a bad menu value', () {
    final bad = Recipe.fromJson({
      'id': 'bad',
      'name': 'bad',
      'kind': 'style',
      'instrument': 'bass',
      'idea': '-',
      'confidence': '-',
      'status': 'draft',
      'sources': [],
      'chain': [
        {'module': 'AMP', 'algorithm': 'Ampage Classic', 'settings': {'Drive': 3, 'Midrange': '999Hz'}},
        {'module': 'AMP', 'algorithm': 'Marshell 50'},
        {'module': 'CAB', 'algorithm': 'No Such Cab'},
      ],
    });
    final errors = bad.validate(catalog);
    expect(errors.any((e) => e.contains('"Drive"')), isTrue);
    expect(errors.any((e) => e.contains('Midrange')), isTrue);
    expect(errors.any((e) => e.contains('used twice')), isTrue);
    expect(errors.any((e) => e.contains('not in the catalog')), isTrue);
  });
}
