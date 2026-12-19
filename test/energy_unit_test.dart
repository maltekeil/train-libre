import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/diary/presentation/dialogs/macro_entry_form.dart';
import 'package:train_libre/features/onboarding/presentation/widgets/unit_system_slide.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/energy_unit.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/widgets/common/macro_badge_row.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late UnitService units;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'unit_system': 'imperial'});
    units = UnitService();
    await units.reload();
  });

  test('integer kcal values survive display rounding and re-entry', () {
    for (final unit in EnergyUnit.values) {
      for (var kcal = 0; kcal <= 10000; kcal++) {
        expect(unit.parseWholeKcal(unit.rounded(kcal).toString()), kcal);
      }
    }
    expect(EnergyUnit.kJ.format(2000), '8368 kJ');
    expect(EnergyUnit.kJ.format(-250), '-1046 kJ');
    expect(EnergyUnit.kJ.parseWholeKcal('418,4'), 100);
    expect(EnergyUnit.kJ.parseWholeKcal('NaN'), isNull);
    expect(EnergyUnit.kJ.parseWholeKcal('-1'), isNull);
    expect(EnergyUnit.kJ.parseWholeKcal(''), isNull);
  });

  test('energy persists independently of metric/imperial settings', () async {
    expect(units.energyUnit, EnergyUnit.kcal);
    expect(units.isImperial, isTrue);
    await units.setEnergyUnit(EnergyUnit.kJ);
    expect(units.isImperial, isTrue);
    await units.setUnitSystem(UnitSystem.metric);
    final restarted = UnitService();
    await restarted.reload();
    expect(restarted.energyUnit, EnergyUnit.kJ);
    expect(restarted.isMetric, isTrue);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(UnitService.energyUnitKey, 'unknown');
    await restarted.reload();
    expect(restarted.energyUnit, EnergyUnit.kcal);
  });

  Widget app(Widget child) => ChangeNotifierProvider.value(
    value: units,
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('onboarding changes live values without changing food data', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Column(
          children: [
            Expanded(
              child: Consumer<UnitService>(
                builder: (context, service, _) => UnitSystemSlide(
                  selectedSystem: service.unitSystem,
                  onSelectSystem: service.setUnitSystem,
                  selectedEnergyUnit: service.energyUnit,
                  onSelectEnergyUnit: service.setEnergyUnit,
                ),
              ),
            ),
            const MacroBadgeRow(kcal: 500, protein: 25),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Energieeinheit'), findsOneWidget);
    expect(find.textContaining('500 kcal'), findsOneWidget);
    await tester.ensureVisible(find.text('kJ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kJ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2092 kJ'), findsOneWidget);
    expect(units.isImperial, isTrue);
    await tester.tap(find.text('kcal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('500 kcal'), findsOneWidget);
  });

  testWidgets(
    'manual kJ input is converted before deriving the missing macro',
    (tester) async {
      await units.setEnergyUnit(EnergyUnit.kJ);
      final key = GlobalKey<MacroEntryFormState>();
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: MacroEntryForm(key: key, initialMealType: 'lunch'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      final energyField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.suffixText == 'kJ',
      );
      final energyIndex = fields.evaluate().toList().indexOf(
        energyField.evaluate().single,
      );
      await tester.enterText(energyField, '418,4');
      await tester.enterText(fields.at(energyIndex + 1), '5');
      await tester.enterText(fields.at(energyIndex + 2), '11');
      await tester.pump();
      expect(key.currentState!.createEntry()!.calories, closeTo(100, 1e-8));
      expect(key.currentState!.createEntry()!.fat, closeTo(4, 1e-8));
    },
  );
}
