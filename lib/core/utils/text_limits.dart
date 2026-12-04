/// Min / max length for text_field, textarea and mobile widgets.
/// Stored in the widget's meta as `minLength` and `maxLength` (absent = no limit).

int? metaInt(Map meta, String key) {
  final v = int.tryParse('${meta[key] ?? ''}');
  return (v == null || v <= 0) ? null : v;
}

/// 'digits' for a phone number, 'characters' for text
String lengthUnit(String type) => type == 'mobile' ? 'digits' : 'characters';

/// Short hint under the field, or null when there is no limit.
String? lengthHint(Map meta, {String unit = 'characters'}) {
  final min = metaInt(meta, 'minLength');
  final max = metaInt(meta, 'maxLength');
  if (min != null && max != null) return '$min to $max $unit';
  if (min != null) return 'At least $min $unit';
  return null; // the max is shown by the field's own counter
}

/// A message when the answer breaks the limits, otherwise null. Empty answers are fine
/// here (the "required" check handles those).
String? lengthProblem(String label, Map meta, dynamic value, {String unit = 'characters'}) {
  if (value is! String || value.trim().isEmpty) return null;

  final len = value.trim().length;
  final min = metaInt(meta, 'minLength');
  final max = metaInt(meta, 'maxLength');
  final name = label.isEmpty ? 'This field' : '"$label"';

  if (min != null && len < min) return '$name needs at least $min $unit.';
  if (max != null && len > max) return '$name can have at most $max $unit.';
  return null;
}