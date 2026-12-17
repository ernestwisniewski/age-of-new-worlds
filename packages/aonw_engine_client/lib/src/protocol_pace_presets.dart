part of 'protocol_match.dart';

// Derived from MatchRules::for_pace_profile. Checked by the Rust pace_presets test.
// Target minutes, turn limit, score fallback, domination percent and hold turns.
const _targetPaces = {
  AonwPaceProfile.standard60: (60, 120, true, 45, 10),
  AonwPaceProfile.normal90: (90, 180, true, 47, 12),
  AonwPaceProfile.long120: (120, 240, true, 50, 14),
};
