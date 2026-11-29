import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundSettingsController extends ChangeNotifier {
  SoundSettingsController(this.prefs)
      : bgm = prefs.getDouble('bgm') ?? .35,
        ambient = prefs.getDouble('ambient') ?? .8,
        motion = prefs.getBool('motion') ?? true;
  final SharedPreferences prefs;
  double bgm, ambient;
  bool motion;
  void setBgm(double v) { bgm=v; prefs.setDouble('bgm',v); notifyListeners(); }
  void setAmbient(double v) { ambient=v; prefs.setDouble('ambient',v); notifyListeners(); }
  void setMotion(bool v) { motion=v; prefs.setBool('motion',v); notifyListeners(); }
}
