import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class FormFilePicker extends StatefulWidget {
  const FormFilePicker({
    super.key,
    required this.label,
    required this.meta,
    required this.currentValue,
    required this.onChanged,
  });

  final String label;
  final Map<String, dynamic> meta;
  final dynamic currentValue;
  final ValueChanged<dynamic> onChanged;

  @override
  State<FormFilePicker> createState() => _FormFilePickerState();
}

class _FormFilePickerState extends State<FormFilePicker> {
  bool _busy = false;

  bool get _multiple => widget.meta['allowMultiple'] == true;
  bool get _allTypes => widget.meta['allowAllFileTypes'] != false;
  int get _maxFiles => _multiple
      ? (int.tryParse('${widget.meta['maxFiles']}') ?? 5).clamp(1, 20).toInt()
      : 1;
  int get _maxMB =>
      (int.tryParse('${widget.meta['maxFileSizeMB']}') ?? 10)
          .clamp(1, 100).toInt();

  Set<String> get _extensions {
    final raw = widget.meta['allowedExtensions'];
    return raw is List
        ? raw.whereType<String>().map((e) => e.toLowerCase()).toSet()
        : <String>{};
  }

  List<Object> get _files {
    final v = widget.currentValue;
    final items = v is List ? v : [v];
    return items.where((e) => e is File || (e is String && e.trim().isNotEmpty))
        .cast<Object>().toList();
  }

  String _name(Object item) {
    final path = item is File ? item.path : item.toString();
    return path.replaceAll('\\', '/').split('/').last;
  }

  String _extension(Object item) {
    final name = _name(item);
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(dot + 1).toLowerCase() : '';
  }

  bool _isImage(Object item) =>
      const {'jpg', 'jpeg', 'png', 'webp', 'gif', 'heic', 'heif'}
          .contains(_extension(item));

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _emit(List<Object> files) {
    if (!mounted) return;
    // Preserve legacy scalar answers for single-file fields.
    // Do not silently discard older attachments if the limit was reduced.
    widget.onChanged(_multiple || files.length > 1
        ? files
        : files.isEmpty ? '' : files.first);
  }

  Future<void> _pick({required bool camera}) async {
    if (_busy) return;
    final existing = _files;
    if (_multiple && existing.length >= _maxFiles) {
      _message('Maximum $_maxFiles files allowed.');
      return;
    }
    if (!_allTypes && _extensions.isEmpty) {
      _message('No allowed file types configured.');
      return;
    }
    if (camera && !_allTypes && !_extensions.any(
      (e) => const {'jpg', 'jpeg', 'png', 'heic', 'heif', 'webp'}.contains(e),
    )) {
      _message('Image attachments are not allowed.');
      return;
    }
    setState(() => _busy = true);
    try {
      final candidates = <File>[];
      if (camera) {
        final image = await ImagePicker().pickImage(source: ImageSource.camera);
        if (image == null) return;
        candidates.add(File(image.path));
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: _allTypes ? FileType.any : FileType.custom,
          allowedExtensions: _allTypes ? null : _extensions.toList(),
          allowMultiple: _multiple,
          withData: false,
        );
        if (result == null) return;
        for (final item in result.files) {
          if (item.path == null) {
            _message('Cannot access ${item.name}.');
            continue;
          }
          candidates.add(File(item.path!));
        }
      }
      if (!mounted) return;
      final accepted = <Object>[if (_multiple) ..._files];
      final errors = <String>[];
      var added = 0;
      for (final file in candidates) {
        if (!_allTypes && !_extensions.contains(_extension(file))) {
          errors.add('${_name(file)}: type not allowed');
          continue;
        }
        try {
          if (await file.length() > _maxMB * 1024 * 1024) {
            errors.add('${_name(file)}: exceeds $_maxMB MB');
            continue;
          }
        } on FileSystemException {
          errors.add('${_name(file)}: cannot read file');
          continue;
        }
        if (accepted.any((e) => e is File && e.path == file.path)) continue;
        if (accepted.length >= _maxFiles) {
          errors.add('${_name(file)}: file count limit reached');
          continue;
        }
        accepted.add(file);
        added++;
      }
      if (!mounted) return;
      if (added > 0) _emit(accepted);
      if (errors.isNotEmpty) _message(errors.join('\n'));
    } catch (e) {
      debugPrint('File picker error: $e');
      _message(camera ? 'Unable to capture image.' : 'Unable to select files.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _size(int bytes) => bytes >= 1024 * 1024
      ? '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB'
      : '${(bytes / 1024).toStringAsFixed(1)} KB';

  @override
  Widget build(BuildContext context) {
    final files = _files;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(TextSpan(
          text: widget.label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          children: [
            if (widget.meta['required'] == true)
              const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
          ],
        )),
        const SizedBox(height: 8),
        Text('${files.length} / $_maxFiles files selected · Maximum $_maxMB MB per file'),
        if (!_allTypes) Text('Allowed: ${_extensions.join(', ')}'),
        const SizedBox(height: 8),
        for (var i = 0; i < files.length; i++)
          Card(
            child: ListTile(
              leading: files[i] is File && _isImage(files[i])
                  ? SizedBox(width: 44, height: 44, child: Image.file(
                      files[i] as File, fit: BoxFit.cover, cacheWidth: 120,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image),
                    ))
                  : const Icon(Icons.insert_drive_file_outlined),
              title: Text(_name(files[i]), maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: files[i] is File
                  ? FutureBuilder<int>(
                      future: (files[i] as File).length(),
                      builder: (context, snapshot) => Text(snapshot.hasData
                          ? _size(snapshot.data!)
                          : snapshot.hasError ? 'File unavailable' : 'Reading size…'),
                    )
                  : const Text('Previously uploaded'),
              trailing: IconButton(
                tooltip: 'Remove attachment',
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: _busy ? null : () {
                  final next = [...files]..removeAt(i);
                  _emit(next);
                },
              ),
            ),
          ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _busy || (_multiple && files.length >= _maxFiles)
                  ? null : () => _pick(camera: true),
              icon: const Icon(Icons.camera_alt, size: 18),
              label: const Text('Camera'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            ),
            ElevatedButton.icon(
              onPressed: _busy || (_multiple && files.length >= _maxFiles)
                  ? null : () => _pick(camera: false),
              icon: const Icon(Icons.folder_open, size: 18),
              label: const Text('Browse Files'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 20),
      ],
    );
  }
}
