import '../../../core/utils/form_frequency.dart';
import 'form_visibility.dart';
import 'form_widget_model.dart';

/// One form in the list (GET /v2/forms). No widgets: see [FormDetail].
class FormItem {
  final String id;
  final String formName;
  final String ownerId;
  final String? ownerName;
  final bool isOwner;
  final bool legacy;
  final String publishStatus; // draft | published
  final VisibilityType visibilityType;
  final FrequencyRule frequency;
  final int schemaVersion;
  final bool canFill;
  final bool isDone; // already filled in the CURRENT period
  final String periodKey;
  final int? responseCount; // only for owners / people who may view responses
  final String? createdAt;
  final String? updatedAt;
  final bool canViewResponses;
  final bool canEditResponses;

  const FormItem({
    required this.id,
    required this.formName,
    required this.ownerId,
    required this.isOwner,
    required this.legacy,
    required this.publishStatus,
    required this.visibilityType,
    required this.frequency,
    required this.schemaVersion,
    required this.canFill,
    required this.isDone,
    required this.periodKey,
    this.ownerName,
    this.responseCount,
    this.createdAt,
    this.updatedAt,
    this.canViewResponses = false,
    this.canEditResponses = false,
  });

  bool get isDraft => publishStatus == 'draft';

  factory FormItem.fromJson(Map<String, dynamic> j) {
    final owner = j['owner'] is Map ? Map<String, dynamic>.from(j['owner']) : <String, dynamic>{};
    final freq = j['frequency'] is Map ? Map<String, dynamic>.from(j['frequency']) : null;

    print('Form item: $j');
    return FormItem(
      id: '${j['id']}',
      formName: '${j['form_name'] ?? ''}',
      ownerId: '${owner['id'] ?? ''}',
      ownerName: owner['name']?.toString(),
      isOwner: j['is_owner'] == true,
      legacy: j['legacy'] == true,
      publishStatus: '${j['publish_status'] ?? 'published'}',
      visibilityType: VisibilityType.fromString(j['visibility_type']?.toString()),
      frequency: FrequencyRule.fromJson(freq),
      schemaVersion: int.tryParse('${j['schema_version']}') ?? 1,
      canFill: j['can_fill'] == true,
      isDone: j['is_done'] == true,
      periodKey: '${j['period_key'] ?? ''}',
      responseCount: j['response_count'] == null ? null : int.tryParse('${j['response_count']}'),
      createdAt: j['created_at']?.toString(),
      updatedAt: j['updated_at']?.toString(),
      canViewResponses: j['can_view_responses'] == true,
      canEditResponses: j['can_edit_responses'] == true,
    );
  }
}

/// One form with its widgets (GET /v2/forms/{id}).
class FormDetail {
  final FormItem item;
  final List<FormWidgetModel> widgets;

  /// who the form is shared with; null when the person may not change the sharing
  final FormVisibility? visibility;

  const FormDetail({required this.item, required this.widgets, this.visibility});

  factory FormDetail.fromJson(Map<String, dynamic> j) {
    final widgets = <FormWidgetModel>[];

    for (final w in (j['form'] as List?) ?? const []) {
      if (w is! Map || w['id'] == null) continue;
      widgets.add(FormWidgetModel(
        id: '${w['id']}',
        type: '${w['type'] ?? 'text_field'}',
        label: '${w['label'] ?? ''}',
        meta: w['meta'] is Map ? Map<String, dynamic>.from(w['meta']) : const {},
      ));
    }

    return FormDetail(
      item: FormItem.fromJson(j),
      widgets: widgets,
      visibility: j['visibility'] is Map
          ? FormVisibility.fromJson(Map<String, dynamic>.from(j['visibility']))
          : null,
    );
  }
}