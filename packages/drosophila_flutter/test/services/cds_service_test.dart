import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_flutter/drosophila_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

TrialMatchResult _makeResult({
  required String nctId,
  required double score,
  required MatchVerdict verdict,
}) {
  return TrialMatchResult(
    trial: TrialModel(nctId: nctId, title: 'Trial $nctId'),
    criterionResults: const [],
    score: score,
    verdict: verdict,
  );
}

void main() {
  group('TrialMatchingCdsService', () {
    late TrialMatchingCdsService service;

    setUp(() {
      service = TrialMatchingCdsService(
        smartAppLaunchUrl: 'https://example.com/launch',
      );
    });

    test('service definition has correct hook', () {
      expect(service.serviceDefinition.hook, 'patient-view');
    });

    test('service definition has prefetch templates', () {
      final prefetch = service.serviceDefinition.prefetch;
      expect(prefetch, isNotNull);
      expect(prefetch!['patient'], contains('patientId'));
    });

    test('returns empty card when no viable matches', () {
      final response = service.buildResponse([
        _makeResult(
          nctId: 'NCT001',
          score: 0,
          verdict: MatchVerdict.notMet,
        ),
      ]);

      expect(response.cards.length, 1);
      expect(response.cards.first.summary, contains('No clinical trial'));
    });

    test('returns card with match count for viable results', () {
      final response = service.buildResponse([
        _makeResult(
          nctId: 'NCT001',
          score: 0.9,
          verdict: MatchVerdict.met,
        ),
        _makeResult(
          nctId: 'NCT002',
          score: 0.7,
          verdict: MatchVerdict.indeterminate,
        ),
        _makeResult(
          nctId: 'NCT003',
          score: 0,
          verdict: MatchVerdict.notMet,
        ),
      ]);

      expect(response.cards.length, 1);
      final card = response.cards.first;
      expect(card.summary, contains('2 clinical trials'));
      expect(card.summary, contains('1 likely eligible'));
      expect(card.summary, contains('1 need review'));
    });

    test('card includes SMART link', () {
      final response = service.buildResponse([
        _makeResult(
          nctId: 'NCT001',
          score: 0.9,
          verdict: MatchVerdict.met,
        ),
      ]);

      final card = response.cards.first;
      expect(card.links, isNotNull);
      expect(card.links!.length, 1);
      expect(card.links!.first.url, 'https://example.com/launch');
    });

    test('card detail mentions top trial', () {
      final response = service.buildResponse([
        _makeResult(
          nctId: 'NCT99999',
          score: 0.95,
          verdict: MatchVerdict.met,
        ),
      ]);

      expect(response.cards.first.detail, contains('NCT99999'));
    });
  });
}
