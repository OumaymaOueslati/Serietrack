import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Unité d'affichage du temps total (cahier : heures ou jours).
enum TimeUnit { hours, days }

class SettingsProvider extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _unitKey = 'time_unit';

  ThemeMode _themeMode = ThemeMode.system;
  TimeUnit _timeUnit = TimeUnit.hours;

  ThemeMode get themeMode => _themeMode;
  TimeUnit get timeUnit => _timeUnit;

  // Lit les réglages enregistrés sur le téléphone (appelé au démarrage).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey);
    // On vérifie l'index pour ne jamais planter avec une valeur corrompue.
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
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners(); // l'écran change tout de suite
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index); // puis on enregistre
  }

  Future<void> setTimeUnit(TimeUnit unit) async {
    _timeUnit = unit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_unitKey, unit.index);
  }
}