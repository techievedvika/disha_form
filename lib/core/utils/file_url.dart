import '../apis/api.dart';

/// Uploaded files are stored on the server as relative paths such as
/// `form_uploads/12/34/abc.jpg`. These helpers turn them into links.

const _imageExt = ['jpg', 'jpeg', 'png', 'webp', 'gif'];

/// true for an answer value that points to an uploaded file
bool isUploadedPath(dynamic v) =>
    v is String && (v.startsWith('form_uploads/') || v.startsWith('company/'));

String fileExtension(String pathOrUrl) {
  final clean = pathOrUrl.split('?').first;
  final dot = clean.lastIndexOf('.');
  return dot < 0 ? '' : clean.substring(dot + 1).toLowerCase();
}

bool isImageFile(String pathOrUrl) => _imageExt.contains(fileExtension(pathOrUrl));

/// full link for a stored path (a full link is returned unchanged)
String fileUrl(String pathOrUrl) {
  if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) return pathOrUrl;

  // Api.baseUrl is like https://host/api/ ; storage is served from https://host/uploads/
  final base = Uri.parse(Api.baseUrl);
  return base.replace(path: '/uploads/$pathOrUrl', query: '').toString().replaceAll(RegExp(r'\?$'), '');
}

String fileName(String pathOrUrl) => pathOrUrl.split('?').first.split('/').last;