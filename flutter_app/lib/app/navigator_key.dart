import 'package:flutter/widgets.dart';

/// Key of the app's root [Navigator]. Widgets mounted above the Navigator (in
/// the `MaterialApp` builder) open their dialogs through it.
final appNavigatorKey = GlobalKey<NavigatorState>();
