// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'J\'Donuts';

  @override
  String get onboardingTitle => 'Round food for every mood';

  @override
  String get letsGetStarted => 'Let\'s get started';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get logIn => 'Log in';

  @override
  String get continueLabel => 'Continue';

  @override
  String get termsNotice =>
      'By continuing, you acknowledge that you have read and agree to our Terms of Use and Privacy Policy.';

  @override
  String get phoneTitle => 'Enter your phone number';

  @override
  String get phoneInvalid => 'Enter a valid Myanmar phone number';

  @override
  String get phoneNotRegistered => 'This number is not registered.';

  @override
  String get registerLink => 'Register';

  @override
  String get otpTitle => 'Verify your number';

  @override
  String get otpInvalid => 'Wrong code. Try again.';

  @override
  String get otpLocked => 'Too many attempts. Tap Resend.';

  @override
  String get nameTitle => 'What\'s your name?';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get nameRequired => 'First name is required';

  @override
  String get nameInvalid => 'Use letters and spaces only (max 50)';

  @override
  String get dobTitle => 'What\'s your date of birth?';

  @override
  String get dobInvalid => 'Enter a real date';

  @override
  String get dobFuture => 'Date can\'t be in the future';

  @override
  String dobTooYoung(int age) {
    return 'You must be at least $age years old';
  }

  @override
  String get welcomeTitle => 'Welcome to the world of J\'donuts';

  @override
  String get letsExplore => 'Let\'s explore';

  @override
  String get offlineBanner => 'You\'re offline. Showing saved data.';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get whatsThis => 'What\'s this?';

  @override
  String get logOut => 'Log out';
}
