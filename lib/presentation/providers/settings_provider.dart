import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TimeUnit { hours, days }

class SettingsProvider extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _unitKey = 'time_unit';
  static const _goalKey = 'annual_goal';

  ThemeMode _themeMode = ThemeMode.system;
  TimeUnit _timeUnit = TimeUnit.hours;
  int _annualGoal = 30; // objectif annuel, en nombre de titres

  ThemeMode get themeMode => _themeMode;
  TimeUnit get timeUnit => _timeUnit;
  int get annualGoal => _annualGoal;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey);
    if (themeIndex != null &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    }
    final unitIndex = prefs.getInt(_unitKey);
    if (unitIndex != null &&
        unitIndex >= 0 &&
        unitIndex < TimeUnit.values.length) {
      _timeUnit = TimeUnit.values[unitIndex];
    }
    final goal = prefs.getInt(_goalKey);
    if (goal != null && goal >= 1 && goal <= 999) _annualGoal = goal;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
  }

  Future<void> setTimeUnit(TimeUnit unit) async {
    _timeUnit = unit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_unitKey, unit.index);
  }

  Future<void> setAnnualGoal(int goal) async {
    _annualGoal = goal.clamp(1, 999).toInt(); // entre 1 et 999
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, _annualGoal);
  }
}
