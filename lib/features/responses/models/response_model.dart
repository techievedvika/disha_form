/// One submitted response (used by "My submissions" and, later, the responses list).
class ResponseItem {
  final String id;
  final String formId;
  final String formName;
  final String? userName; // only in the owner's responses list
  final String? userEmail;
  final String periodKey;
  final String? submittedAt;
  final bool edited;
  final Map<String, dynamic> answers; // {widgetId: value}
  final bool canEdit;

  const ResponseItem({
    required this.id,
    required this.formId,
    required this.formName,
    required this.periodKey,
    required this.edited,
    required this.answers,
    this.userName,
    this.userEmail,
    this.submittedAt,
    this.canEdit = false,
  });

  factory ResponseItem.fromJson(Map<String, dynamic> j, {String? formId, String? formName}) {
    final form = j['form'] is Map ? Map<String, dynamic>.from(j['form']) : <String, dynamic>{};
    final user = j['user'] is Map ? Map<String, dynamic>.from(j['user']) : <String, dynamic>{};

    print('Response item: $j');
    return ResponseItem(
      id: '${j['id']}',
      formId: '${form['id'] ?? formId ?? ''}',
      formName: '${form['form_name'] ?? formName ?? ''}',
      userName: user['name']?.toString(),
      userEmail: user['email']?.toString(),
      periodKey: '${j['period_key'] ?? ''}',
      submittedAt: j['submitted_at']?.toString(),
      edited: j['edited'] == true,
      answers: j['answers'] is Map ? Map<String, dynamic>.from(j['answers']) : <String, dynamic>{},
      canEdit: j['can_edit'] == true,
    );
  }
}

class ResponsePage {
  final List<ResponseItem> items;
  final int currentPage;
  final int lastPage;

  const ResponsePage(this.items, this.currentPage, this.lastPage);

  bool get hasMore => currentPage < lastPage;
}

/// Turns any stored answer into readable text.
String answerText(dynamic v) {
  if (v == null) return '-';
  if (v is bool) return v ? 'Yes' : 'No';
  if (v is List) return v.isEmpty ? '-' : v.map(answerText).join(', ');
  if (v is Map) {
    return v.isEmpty ? '-' : v.entries.map((e) => '${e.key}: ${answerText(e.value)}').join('; ');
  }
  final s = '$v'.trim();
  return s.isEmpty ? '-' : s;
}