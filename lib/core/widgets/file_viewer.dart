import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/file_url.dart';

/// Opens an uploaded file: images inside the app (zoom with two fingers),
/// documents (pdf, doc, xls ...) in the phone's own app for that type.
Future<void> openRemoteFile(BuildContext context, String pathOrUrl) async {
  final url = fileUrl(pathOrUrl);

  if (isImageFile(url)) {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ImageViewerScreen(url: url)));
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) throw Exception('cannot open');
  } catch (_) {
    messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('No app found to open this file.')));
  }
}

class ImageViewerScreen extends StatelessWidget {
  final String url;
  const ImageViewerScreen({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(fileName(url), style: const TextStyle(fontSize: 14)),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: 'Open outside the app',
            onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          child: Image.network(
            url,
            loadingBuilder: (_, child, p) => p == null ? child : const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, __, ___) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Could not load the image.', style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}