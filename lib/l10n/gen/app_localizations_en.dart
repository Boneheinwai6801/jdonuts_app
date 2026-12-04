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
  String get logIn => 'Log In';

  @override
  String get continueLabel => 'Continue';

  @override
  String get loadingStatus => 'Please wait…';

  @override
  String termsNotice(String termsOfUse, String privacyPolicy) {
    return 'By continuing, you acknowledge that you have read and agree to our $termsOfUse and $privacyPolicy.';
  }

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
  String get welcomeTitle => 'Welcome to the world of J’Donuts';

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

  @override
  String get resend => 'Resend';

  @override
  String resendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get month => 'Month';

  @override
  String get day => 'Day';

  @override
  String get year => 'Year';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get home => 'Home';

  @override
  String get rewards => 'Rewards';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguage => 'App language';

  @override
  String get accountProfile => 'Your account';

  @override
  String get menu => 'Menu';

  @override
  String get seasonal => 'Seasonal specials';

  @override
  String get popular => 'Popular';

  @override
  String get orderAgain => 'Order again';

  @override
  String get shopsNearYou => 'J’Donut shops near you';

  @override
  String get newLabel => 'New';

  @override
  String get quantity => 'Quantity';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get cartAdded => 'Added to cart';

  @override
  String get noItems => 'Nothing here yet';

  @override
  String get earn => 'Earn';

  @override
  String get gift => 'Gift';

  @override
  String get eatMore => 'Eat more earn more';

  @override
  String get points => 'points';

  @override
  String get pointsToNext => 'points to next tier';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get retry => 'Retry';

  @override
  String get back => 'Back';

  @override
  String discount(int percent) {
    return '$percent% off';
  }

  @override
  String rewardCount(int count) {
    return 'Rewards ($count)';
  }

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get codeLabel => 'Verification code';

  @override
  String continueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get close => 'Close';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get facebook => 'Facebook';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get silver => 'Silver';

  @override
  String get gold => 'Gold';

  @override
  String get platinum => 'Platinum';

  @override
  String get currentTier => 'You’re here now';

  @override
  String get rewardsTitle => 'J’ Donuts Rewards';

  @override
  String get rewardTotalPoints => 'Total points';

  @override
  String get rewardTierUpcoming => 'You’ll be here soon';

  @override
  String rewardTierRemaining(String points, String tier) {
    return '$points pts remaining to become $tier';
  }

  @override
  String get wallet => 'Wallet';

  @override
  String tierProgress(String amount) {
    return '$amount points to next tier';
  }

  @override
  String nearbyShopsCount(int count) {
    return 'There are $count J’Donut shops near you.';
  }

  @override
  String get exploreNow => 'Explore now';

  @override
  String get orderOnline => 'Order online';

  @override
  String get seasonalPromotions => 'Seasonal, Promotion Products';

  @override
  String get seasonalHomeTitle => 'Seasonal specials💕';

  @override
  String get popularHomeTitle => 'Popular 🔥';

  @override
  String get seasonalCatalogTitle => 'Seasonal specials';

  @override
  String get popularCatalogTitle => 'Popular';

  @override
  String get catalogSearch => 'Search';

  @override
  String catalogPrice(String amount) {
    return '$amount Ks';
  }
}
