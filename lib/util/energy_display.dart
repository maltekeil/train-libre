import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../generated/app_localizations.dart';
import '../services/energy_unit.dart';
import '../services/unit_service.dart';

extension EnergyDisplay on BuildContext {
  /// Subscribe in build methods. Standalone previews without settings use kcal.
  EnergyUnit get energyUnit =>
      watch<UnitService?>()?.energyUnit ?? EnergyUnit.kcal;

  /// Use outside build methods (initial form values and event handlers).
  EnergyUnit get readEnergyUnit =>
      read<UnitService?>()?.energyUnit ?? EnergyUnit.kcal;
}

extension EnergyLabels on EnergyUnit {
  String title(AppLocalizations l10n) =>
      this == EnergyUnit.kJ ? l10n.energy : l10n.calories;

  String choice(AppLocalizations l10n) =>
      '${this == EnergyUnit.kJ ? l10n.kilojoules : l10n.kilocalories} ($symbol)';
}
