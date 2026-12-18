import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('technology effects retain their targets, ranges and units', () {
    final production =
        AonwTechnologyEffect.fromJson({
              'kind': 'strategicResourceProduction',
              'resource': 'iron',
              'amount': 3,
            })
            as AonwResourceProductionEffect;
    expect(production.resource, AonwResourceType.iron);
    expect(production.amount, 3);
    for (final kind in AonwTechnologyMultiplierKind.values) {
      final effect =
          AonwTechnologyEffect.fromJson({
                'kind': kind.name,
                'basisPoints': 1250,
              })
              as AonwTechnologyMultiplier;
      expect(effect.kind, kind);
      expect(effect.basisPoints, 1250);
    }
    for (final kind in AonwTechnologyBonusKind.values) {
      final effect =
          AonwTechnologyEffect.fromJson({'kind': kind.name, 'amount': 2})
              as AonwTechnologyBonus;
      expect(effect.kind, kind);
      expect(effect.amount, 2);
    }
    final stats =
        AonwTechnologyEffect.fromJson({
              'kind': 'armyCombatStatsBonus',
              'attack': 3,
              'defense': -1,
              'hitPoints': 0,
            })
            as AonwArmyCombatStatsBonus;
    expect((stats.attack, stats.defense, stats.hitPoints), (3, -1, 0));
  });

  test('opportunities keep their own discount and immutable conditions', () {
    final fields = AonwTechnologyBoost.fromJson({
      'condition': {
        'kind': 'improvementCount',
        'improvement': 'riverFarm',
        'count': 2,
      },
      'discountBasisPoints': 1250,
    });
    final condition = fields.condition as AonwImprovementCountCondition;
    expect(condition.improvement, AonwFieldImprovementKind.riverFarm);
    expect(condition.count, 2);
    expect(fields.discountBasisPoints, 1250);
    final items = ['wheat', 'rice'];
    final boost = AonwTechnologyBoost.fromJson({
      'condition': {'kind': 'controlsAnyResource', 'resources': items},
      'discountBasisPoints': 2500,
    });
    items.clear();
    final resources =
        (boost.condition as AonwResourceControlCondition).resources;
    expect(resources, [AonwResourceType.wheat, AonwResourceType.rice]);
    expect(resources.clear, throwsUnsupportedError);
  });

  test(
    'malformed definitions cannot become client rules or display instructions',
    () {
      for (final effect in [
        {'kind': 'globalGoldMultiplier', 'basisPoints': -1},
        {'kind': 'armyProductionMultiplier', 'basisPoints': 0x100000000},
        {'kind': 'cityScienceBonus', 'amount': 0x80000000},
        {'kind': 'cityDefenseBonus', 'amount': -0x80000001},
        {'kind': 'armyCombatStatsBonus', 'attack': 2, 'defense': 0},
        {
          'kind': 'strategicResourceProduction',
          'resource': 'unknown',
          'amount': 2,
        },
        {'kind': 'cityScienceBonus', 'amount': 1, 'icon': 'science'},
        {'kind': 'unrecognized'},
      ]) {
        expect(
          () => AonwTechnologyEffect.fromJson(effect),
          throwsFormatException,
        );
      }
      for (final condition in [
        {'kind': 'improvementCount', 'improvement': 'farm', 'count': 0},
        {'kind': 'improvementCount', 'improvement': 'unknown', 'count': 1},
        {'kind': 'controlsAnyResource', 'resources': <String>[]},
        {
          'kind': 'controlsAnyResource',
          'resources': ['rice', 'rice'],
        },
        {
          'kind': 'controlsAnyResource',
          'resources': ['rice'],
          'selected': true,
        },
        {'kind': 'unrecognized'},
      ]) {
        expect(
          () => AonwTechnologyBoostCondition.fromJson(condition),
          throwsFormatException,
        );
      }
      for (final points in [-1, 10001, 1.5, '25%']) {
        expect(
          () => AonwTechnologyBoost.fromJson({
            'condition': {
              'kind': 'controlsAnyResource',
              'resources': ['iron'],
            },
            'discountBasisPoints': points,
          }),
          throwsFormatException,
        );
      }
    },
  );
}
