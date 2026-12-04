import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/text_limits.dart';

/// "Minimum / Maximum characters" settings for text_field and textarea (used in the Configure sheet).
class TextLengthConfig extends StatelessWidget {
  final String id;
  final Map<String, dynamic> meta;
  final ValueChanged<Map<String, dynamic>> onChanged;

  /// 'characters' (text) or 'digits' (phone number)
  final String unit;

  const TextLengthConfig({super.key, required this.id, required this.meta, required this.onChanged, this.unit = 'characters'});

  void _set(String key, String text) {
    final next = Map<String, dynamic>.from(meta);
    final n = int.tryParse(text.trim());
    if (n == null || n <= 0) {
      next.remove(key); // empty = no limit
    } else {
      next[key] = n;
    }
    onChanged(next);
  }

  Widget _field(String key, String label) {
    return Expanded(
      child: TextFormField(
        key: ValueKey('${id}_$key'),
        initialValue: metaInt(meta, key)?.toString() ?? '',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
        decoration: InputDecoration(
          labelText: label,
          hintText: 'No limit',
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        onChanged: (v) => _set(key, v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final min = metaInt(meta, 'minLength');
    final max = metaInt(meta, 'maxLength');
    final bad = min != null && max != null && min > max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(width: 4, height: 20, decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(unit == 'digits' ? 'Number length' : 'Text length', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _field('minLength', 'Minimum $unit'),
          const SizedBox(width: 12),
          _field('maxLength', 'Maximum $unit'),
        ]),
        if (bad)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Minimum cannot be more than maximum.', style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}