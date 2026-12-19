/// Energy in the data model, nutrition algorithms and exchange formats is kcal.
/// Convert at UI boundaries only, rounding once for whole-number fields.
enum EnergyUnit {
  kcal('kcal', 1),
  kJ('kJ', 4.184);

  const EnergyUnit(this.symbol, this._perKcal);

  final String symbol;
  final double _perKcal;

  bool get isKilojoules => this == EnergyUnit.kJ;

  double display(num kcal) => kcal * _perKcal;
  double toKcal(num displayed) => displayed / _perKcal;
  int rounded(num kcal) => display(kcal).round();
  String format(num kcal) => '${rounded(kcal)} $symbol';

  int? parseWholeKcal(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite || value < 0) return null;
    return toKcal(value).round();
  }
}
