import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/utils/file_url.dart';
import '../../features/responses/models/response_model.dart';
import 'file_viewer.dart';

/// Shows one answer. Uploaded files become tappable thumbnails / file chips,
/// everything else is plain text.
class AnswerView extends StatelessWidget {
  final dynamic value;
  const AnswerView({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final files = <String>[
      if (isUploadedPath(value)) value as String,
      if (value is List) ...value.where(isUploadedPath).cast<String>(),
    ];

    if (files.isEmpty) {
      return Text(answerText(value), style: GoogleFonts.poppins(fontSize: 15));
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: files.map((f) => _tile(context, f)).toList(),
    );
  }

  Widget _tile(BuildContext context, String path) {
    final url = fileUrl(path);

    if (isImageFile(url)) {
      return InkWell(
        onTap: () => openRemoteFile(context, url),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            url,
            width: 110,
            height: 110,
            fit: BoxFit.cover,
            loadingBuilder: (_, child, p) => p == null
                ? child
                : const SizedBox(width: 110, height: 110, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
            errorBuilder: (_, __, ___) => const SizedBox(width: 110, height: 110, child: Icon(Icons.broken_image)),
          ),
        ),
      );
    }

    return ActionChip(
      avatar: Icon(fileExtension(url) == 'pdf' ? Icons.picture_as_pdf : Icons.insert_drive_file, size: 18),
      label: Text(fileName(url), overflow: TextOverflow.ellipsis),
      onPressed: () => openRemoteFile(context, url),
    );
  }
}