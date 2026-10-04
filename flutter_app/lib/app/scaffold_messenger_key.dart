import 'package:flutter/material.dart';

/// Key of the app-wide [ScaffoldMessenger]. Code that is not under a screen (for
/// example a listener in the root widget, whose context sits above the
/// `MaterialApp`) shows its snack bars through it.
final appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
