/// Shared text normalization and regex patterns for criteria parsing.
library;

/// Normalize criterion text for matching.
String normalizeText(String text) {
  var normalized = text.trim().toLowerCase();
  // Collapse whitespace
  normalized = normalized.replaceAll(RegExp(r'\s+'), ' ');
  // Normalize common unicode
  normalized = normalized
      .replaceAll('≥', '>=')
      .replaceAll('≤', '<=')
      .replaceAll('×', 'x')
      .replaceAll('μ', 'u')
      .replaceAll('\u2265', '>=')
      .replaceAll('\u2264', '<=');
  return normalized;
}

// --- Numeric patterns ---

/// Matches numeric values with optional decimals (e.g., "1500", "3.5").
final numericPattern = RegExp(r'(\d+(?:\.\d+)?)');

/// Matches comparators: >=, <=, >, <, =
final comparatorPattern = RegExp('(>=|<=|>(?!=)|<(?!=)|=)');

/// Matches a comparator followed by a number.
final comparatorValuePattern = RegExp(
  r'(>=|<=|>(?!=)|<(?!=)|=)\s*(\d+(?:\.\d+)?)',
);

/// Matches "at least N" or "minimum N" or "no less than N" phrasing.
final atLeastPattern = RegExp(
  r'(?:at\s+least|minimum|no\s+less\s+than|not\s+less\s+than)\s+(\d+(?:\.\d+)?)',
);

/// Matches "no more than N" or "at most N" or "maximum N" or "up to N".
final noMoreThanPattern = RegExp(
  r'(?:no\s+more\s+than|at\s+most|maximum|up\s+to|not?\s+(?:to\s+)?exceed)\s+(\d+(?:\.\d+)?)',
);

/// Matches "N or more" or "N or greater" or "N or above".
final nOrMorePattern = RegExp(
  r'(\d+(?:\.\d+)?)\s*(?:or\s+more|or\s+greater|or\s+above|\+)',
);

/// Matches "N or less" or "N or below" or "N or fewer".
final nOrLessPattern = RegExp(
  r'(\d+(?:\.\d+)?)\s*(?:or\s+less|or\s+below|or\s+fewer)',
);

// --- Age patterns ---

/// Matches age expressions like "18 years", "≥18 years of age", "age >=65".
final agePattern = RegExp(
  r'(?:age\s*(?:of\s*)?)?'
  r'(>=|<=|>|<|≥|≤)?\s*'
  r'(\d+)\s*'
  r'(?:years?\s*(?:of\s+age|old)?|yrs?)',
  caseSensitive: false,
);

/// Matches age range like "18 to 75 years" or "18-75 years".
final ageRangePattern = RegExp(
  r'(\d+)\s*(?:to|-)\s*(\d+)\s*(?:years?\s*(?:of\s+age|old)?|yrs?)',
  caseSensitive: false,
);

// --- Unit patterns ---

/// Common lab units.
final unitPattern = RegExp(
  r'(cells?/[uμ]l|/[uμ]l|mg/dl|g/dl|u/l|iu/l|ml/min(?:/1\.73\s*m2)?|'
  r'ng/ml|pg/ml|meq/l|mmol/l|x\s*(?:10\^?[39]|uln)|%|'
  r'x\s*10\s*\^\s*\d+/[uμ]?l)',
  caseSensitive: false,
);

// --- ULN/LLN patterns ---

/// Matches "X times ULN" or "X x ULN" patterns.
final ulnPattern = RegExp(
  r'(>=|<=|>|<|≥|≤)?\s*(\d+(?:\.\d+)?)\s*(?:x|times?)\s*(?:the\s+)?'
  r'(?:upper\s+limit\s+of\s+normal|uln)',
  caseSensitive: false,
);

/// Matches "X times LLN" or "X x LLN" patterns.
final llnPattern = RegExp(
  r'(>=|<=|>|<|≥|≤)?\s*(\d+(?:\.\d+)?)\s*(?:x|times?)\s*(?:the\s+)?'
  r'(?:lower\s+limit\s+of\s+normal|lln)',
  caseSensitive: false,
);
