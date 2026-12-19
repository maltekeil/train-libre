import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as legacy;
import 'package:material_ui/material_ui.dart' as material_ui;

import '../generated/app_localizations.dart';

/// Flutter 3.50 generates delegates for the migrated UI packages. Dependencies
/// using Flutter's original Material and Cupertino types need both sets.
const List<LocalizationsDelegate<dynamic>> appLocalizationDelegates = [
  AppLocalizations.delegate,
  ...material_ui.GlobalMaterialLocalizations.delegates,
  legacy.GlobalMaterialLocalizations.delegate,
  legacy.GlobalCupertinoLocalizations.delegate,
];
