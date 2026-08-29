import 'package:drosophila_core/src/models/structured_value.dart';

/// Base class for criterion value extractors.
// A strategy interface with several implementations selected at runtime,
// not a single function: the lint cannot see the subclasses.
// ignore: one_member_abstracts
abstract class CriterionExtractor {
  /// Attempt to extract a structured value from the given text.
  ///
  /// Returns null if extraction fails.
  StructuredValue? extract(String text);
}
