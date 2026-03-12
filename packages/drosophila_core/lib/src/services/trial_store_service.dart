import 'package:drosophila_core/src/models/trial_model.dart';

/// Local cache for parsed trials.
///
/// Simple in-memory cache for now; can be extended with persistent storage.
class TrialStoreService {
  final Map<String, TrialModel> _cache = {};

  /// Store a trial in the cache.
  void store(TrialModel trial) {
    _cache[trial.nctId] = trial;
  }

  /// Store multiple trials.
  void storeAll(List<TrialModel> trials) {
    for (final trial in trials) {
      _cache[trial.nctId] = trial;
    }
  }

  /// Retrieve a trial by NCT ID.
  TrialModel? get(String nctId) => _cache[nctId];

  /// Get all cached trials.
  List<TrialModel> getAll() => _cache.values.toList();

  /// Check if a trial is cached.
  bool contains(String nctId) => _cache.containsKey(nctId);

  /// Remove a trial from the cache.
  void remove(String nctId) => _cache.remove(nctId);

  /// Clear all cached trials.
  void clear() => _cache.clear();

  /// Number of cached trials.
  int get count => _cache.length;
}
