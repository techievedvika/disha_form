// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../logic/bloc/form_builder/form_builder_bloc.dart';
// import '../../../logic/bloc/form_builder/form_builder_state.dart';
// import '../../logic/bloc/form_builder/form_builder_event.dart';
// import '../widgets/form_canvas.dart';
// import '../../service/form_repository.dart';
// import '../widgets/normal_widgets/custom_appbar.dart';
// import '../widgets/normal_widgets/custom_dragable_drawer.dart';
// import 'form_preview_screen.dart';
//
// class FormBuilderScreen extends StatefulWidget {
//   final String? formId;
//
//   const FormBuilderScreen({super.key, this.formId});
//
//   @override
//   State<FormBuilderScreen> createState() => _FormBuilderScreenState();
// }
//
// class _FormBuilderScreenState extends State<FormBuilderScreen> {
//   String _currentUserId = '';
//   bool _isLoadingUser = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserId();
//   }
//
//   // Fetch userId once when screen initializes
//   Future<void> _loadUserId() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       setState(() {
//         _currentUserId = prefs.getString('user_id')!;
//         _isLoadingUser = false;
//       });
//     } catch (e) {
//       setState(() => _isLoadingUser = false);
//     }
//   }
//
//   void _showSaveFormDialog(BuildContext context) {
//     if (_currentUserId == '' || _currentUserId.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please log in to save forms')),
//       );
//       return;
//     }
//
//     final formNameController = TextEditingController();
//     final formKey = GlobalKey<FormState>();
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//           child: Container(
//             width: 400,
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(20),
//               gradient: LinearGradient(
//                 colors: [Colors.white, Colors.indigo.shade50],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Colors.indigo.shade400, Colors.indigo.shade600],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: const Icon(Icons.save_rounded, color: Colors.white, size: 28),
//                     ),
//                     const SizedBox(width: 16),
//                     Text(
//                       'Save Form',
//                       style: GoogleFonts.poppins(
//                         fontSize: 22,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.indigo.shade900,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 Form(
//                   key: formKey,
//                   child: TextFormField(
//                     controller: formNameController,
//                     decoration: InputDecoration(
//                       labelText: 'Form Name',
//                       prefixIcon: const Icon(Icons.edit_rounded),
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                     ),
//                     validator: (val) => (val == null || val.trim().isEmpty) ? 'Enter a name' : null,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     TextButton(
//                       onPressed: () => Navigator.pop(dialogContext),
//                       child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade700)),
//                     ),
//                     const SizedBox(width: 12),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.indigo.shade600,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                       onPressed: () {
//                         if (formKey.currentState!.validate()) {
//                           final name = formNameController.text.trim();
//                           Navigator.pop(dialogContext);
//                           _executeSave(context,name); // Need to pass userId who created form
//                         }
//                       },
//                       child: const Text('Save'),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   void _executeSave(BuildContext context,String formName) async {
//     final scaffoldMessenger = ScaffoldMessenger.of(context);
//
//     scaffoldMessenger.showSnackBar(
//       const SnackBar(content: Text('Saving form...')),
//     );
//
//     try {
//       final repo = FormRepository();
//
//       final widgets = context.read<FormBuilderBloc>().state.widgets;
//
//       final savedFormId = await repo.saveForm(widgets, _currentUserId, formName);
//
//       scaffoldMessenger.hideCurrentSnackBar();
//       scaffoldMessenger.showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.green,
//           content: Text('Form saved successfully!'),
//         ),
//       );
//     } catch (e) {
//       scaffoldMessenger.hideCurrentSnackBar();
//       scaffoldMessenger.showSnackBar(
//         SnackBar(backgroundColor: Colors.red, content: Text('Error: $e')),
//       );
//       print('Error: $e');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) {
//         final bloc = FormBuilderBloc();
//         if (widget.formId != null) {
//           bloc.add(LoadFormEvent(widget.formId!,_currentUserId));
//         }
//         return bloc;
//       },
//       child: Builder(
//         builder: (context) {
//           return Scaffold(
//             appBar: CustomAppBar(
//               title: "Create Form",
//               actions: [
//                 IconButton(
//                     icon: const Icon(Icons.play_arrow_outlined, color: Colors.white),
//                     tooltip: 'View Form Preview',
//                     onPressed: () {
//                       final widgets = context.read<FormBuilderBloc>().state.widgets;
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => FormPreviewScreen(formFields: widgets),
//                         ),
//                       );
//                     }
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.list_alt, color: Colors.white),
//                   tooltip: 'View My Forms',
//                   onPressed: () {
//                     Navigator.pop(
//                       context,
//                     );
//                   },
//                 ),
//                 BlocBuilder<FormBuilderBloc, FormBuilderState>(
//                   builder: (context, state) {
//                     return IconButton(
//                       icon: const Icon(Icons.save, color: Colors.white),
//                       onPressed: (state.widgets.isEmpty || _isLoadingUser)
//                           ? null
//                           : () => _showSaveFormDialog(context),
//                     );
//                   },
//                 ),
//               ],
//             ),
//             body: Row(
//               children: [
//                 const DraggableWidgetDrawer(),
//                 const Expanded(child: FormCanvas()),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/form_frequency.dart';
import '../../data/models/form_visibility.dart';
import '../../data/models/user_session_model.dart';
import '../../logic/bloc/form_builder/form_builder_bloc.dart';
import '../../logic/bloc/form_builder/form_builder_event.dart';
import '../../logic/bloc/form_builder/form_builder_state.dart';
import '../../service/api_client.dart';
import '../../service/form_service.dart';
import '../../service/session_service.dart';
import '../widgets/form_canvas.dart';
import '../widgets/form_settings_sheet.dart';
import '../widgets/normal_widgets/custom_appbar.dart';
import '../widgets/normal_widgets/custom_dragable_drawer.dart';
import 'form_preview_screen.dart';

/// Create (formId == null) or edit a form. Pops with `true` when something was saved.
class FormBuilderScreen extends StatefulWidget {
  final String? formId;
  const FormBuilderScreen({super.key, this.formId});

  @override
  State<FormBuilderScreen> createState() => _FormBuilderScreenState();
}

class _FormBuilderScreenState extends State<FormBuilderScreen> {
  final FormBuilderBloc _bloc = FormBuilderBloc();

  bool _loading = false;
  bool _saving = false;
  String? _loadError;

  String _name = '';
  bool _publish = true;
  FrequencyRule _frequency = const FrequencyRule(frequency: FormFrequency.once);
  FormVisibility? _visibility; // null = person may not change sharing (edit mode only)

  bool get _editing => widget.formId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      _load();
    } else {
      // new form: the creator picks the sharing, default everyone
      _visibility = const FormVisibility(type: VisibilityType.all);
      _publish = true;
    }
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final d = await FormService.get(widget.formId!);
      _name = d.item.formName;
      _publish = !d.item.isDraft;
      _frequency = d.item.frequency;
      _visibility = d.visibility;
      _bloc.add(SetWidgetsEvent(d.widgets));
    } on ApiException catch (e) {
      _loadError = e.message;
    } catch (_) {
      _loadError = 'Could not open the form.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final widgets = _bloc.state.widgets;
    if (widgets.isEmpty) return;

    final s = await showFormSettingsSheet(
      context,
      editing: _editing,
      initial: FormSettings(name: _name, publish: _publish, frequency: _frequency, visibility: _visibility),
    );
    if (s == null || !mounted) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      if (_editing) {
        await FormService.update(widget.formId!, name: s.name, widgets: widgets, frequency: s.frequency, publish: s.publish);
        if (s.visibility != null && _visibility != null) {
          await FormService.setVisibility(widget.formId!, s.visibility!);
        }
      } else {
        await FormService.create(
          name: s.name,
          widgets: widgets,
          visibility: s.visibility ?? const FormVisibility(type: VisibilityType.all),
          frequency: s.frequency,
          publish: s.publish,
        );
      }
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Form saved')));
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Could not save the form')));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: const CustomAppBar(title: 'Edit form'),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_loadError!),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ]),
        ),
      );
    }

    return BlocProvider.value(
      value: _bloc,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: CustomAppBar(
            title: _editing ? 'Edit form' : 'Create form',
            actions: [
              IconButton(
                icon: const Icon(Icons.play_arrow_outlined, color: Colors.white),
                tooltip: 'Preview',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FormPreviewScreen(formFields: _bloc.state.widgets)),
                ),
              ),
              BlocBuilder<FormBuilderBloc, FormBuilderState>(
                builder: (context, state) => _saving
                    ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                )
                    : IconButton(
                  icon: const Icon(Icons.save, color: Colors.white),
                  tooltip: 'Save',
                  onPressed: state.widgets.isEmpty ? null : _save,
                ),
              ),
            ],
          ),
          body: Row(
            children: const [
              DraggableWidgetDrawer(),
              Expanded(child: FormCanvas()),
            ],
          ),
        ),
      ),
    );
  }
}