import 'package:drosophila_core/src/models/structured_value.dart';

/// Base class for criterion value extractors.
abstract class CriterionExtractor {
  /// Attempt to extract a structured value from the given text.
  ///
  /// Returns null if extraction fails.
  StructuredValue? extract(String text);
}
