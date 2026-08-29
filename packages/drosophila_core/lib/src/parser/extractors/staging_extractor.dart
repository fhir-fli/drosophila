import 'package:drosophila_core/src/mappings/staging_mappings.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';

/// Extracts cancer staging requirements from criterion text.
class StagingExtractor extends CriterionExtractor {
  static final _stageRangePattern = RegExp(
    r'stage\s*([0-4ivxIVX]+[a-cA-C]?)\s*'
    r'(?:to|-|through)\s*(?:stage\s*)?([0-4ivxIVX]+[a-cA-C]?)',
    caseSensitive: false,
  );

  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);
    final stages = <String>{};

    // Try stage range: "Stage III to IV"
    final rangeMatch = _stageRangePattern.firstMatch(normalized);
    if (rangeMatch != null) {
      final start = _normalizeStage(rangeMatch.group(1)!);
      final end = _normalizeStage(rangeMatch.group(2)!);
      if (start != null && end != null) {
        final startOrder = stageOrder[start];
        final endOrder = stageOrder[end];
        if (startOrder != null && endOrder != null) {
          for (final entry in stageOrder.entries) {
            if (entry.value >= startOrder && entry.value <= endOrder) {
              stages.add(entry.key);
            }
          }
        }
      }
    }

    // Try stage list: "Stage III, IV" or "Stage III or IV"
    if (stages.isEmpty) {
      // Extract all stage mentions
      final stageTokenPattern = RegExp(
        r'stage\s*([0-4ivxIVX]+[a-cA-C]?)',
        caseSensitive: false,
      );
      for (final match in stageTokenPattern.allMatches(normalized)) {
        final stage = _normalizeStage(match.group(1)!);
        if (stage != null) stages.add(stage);
      }
    }

    // Check for "metastatic" / "locally advanced"
    if (stages.isEmpty) {
      if (normalized.contains('metastatic')) stages.add('IV');
      if (normalized.contains('locally advanced')) stages.add('III');
      if (normalized.contains('unresectable')) {
        stages.addAll(['III', 'IV']);
      }
      if (normalized.contains('advanced')) {
        stages.addAll(['III', 'IV']);
      }
    }

    if (stages.isEmpty) return null;

    return StagingRequirement(
      acceptedStages: stages.toList()..sort(_compareStages),
    );
  }

  static String? _normalizeStage(String raw) {
    final lookup = 'stage ${raw.toLowerCase()}';
    return stageNormalization[lookup] ?? stageNormalization[raw.toLowerCase()];
  }

  static int _compareStages(String a, String b) {
    final orderA = stageOrder[a] ?? 0;
    final orderB = stageOrder[b] ?? 0;
    if (orderA != orderB) return orderA.compareTo(orderB);
    return a.compareTo(b);
  }
}
