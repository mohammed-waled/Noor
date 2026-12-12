import 'package:flutter/foundation.dart';

/// حالة الجلسة اللي الراوتر بيحرسها (هل المستخدم خلّص شاشة الإعداد الأول مرة؟).
class AppSession extends ChangeNotifier {
  AppSession({required bool onboardingDone}) {
    _onboardingDone = onboardingDone;
  }

  bool _onboardingDone = false;

  bool get onboardingDone => _onboardingDone;

  void completeOnboarding() {
    if (_onboardingDone) {
      return;
    }
    _onboardingDone = true;
    notifyListeners();
  }

  void restartOnboarding() {
    if (!_onboardingDone) {
      return;
    }
    _onboardingDone = false;
    notifyListeners();
  }
}
