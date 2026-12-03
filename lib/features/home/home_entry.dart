import 'package:flutter/widgets.dart';
import '../../core/session/user_session_model.dart';
import 'home_shell.dart';

/// The first screen after login / app start.
Widget buildHome(UserSession session) => HomeShell(session: session);