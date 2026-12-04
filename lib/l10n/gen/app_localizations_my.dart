// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get appTitle => 'ဂျေဒိုးနပ်';

  @override
  String get onboardingTitle => 'အချိန်တိုင်းအတွက် ဒိုးနပ်';

  @override
  String get letsGetStarted => 'စတင်လိုက်ပါ';

  @override
  String get alreadyHaveAccount => 'အကောင့်ရှိပြီးပြီလား။';

  @override
  String get logIn => 'ဝင်ရန်';

  @override
  String get continueLabel => 'ဆက်လုပ်ရန်';

  @override
  String get loadingStatus => 'ခဏစောင့်ပါ…';

  @override
  String termsNotice(String termsOfUse, String privacyPolicy) {
    return 'ဆက်လက်လုပ်ဆောင်ခြင်းဖြင့် ကျွန်ုပ်တို့၏ $termsOfUse နှင့် $privacyPolicy ကို ဖတ်ရှုပြီး သဘောတူကြောင်း အတည်ပြုပါသည်။';
  }

  @override
  String get phoneTitle => 'ဖုန်းနံပါတ် ထည့်ပါ';

  @override
  String get phoneInvalid => 'မှန်ကန်သော မြန်မာဖုန်းနံပါတ် ထည့်ပါ';

  @override
  String get phoneNotRegistered => 'ဤနံပါတ်ကို စာရင်းမသွင်းရသေးပါ။';

  @override
  String get registerLink => 'စာရင်းသွင်းရန်';

  @override
  String get otpTitle => 'သင့်နံပါတ်ကို အတည်ပြုပါ';

  @override
  String get otpInvalid => 'ကုဒ်မှားနေပါသည်။ ထပ်ကြိုးစားပါ။';

  @override
  String get otpLocked => 'ကြိုးစားမှုများလွန်းပါသည်။ ထပ်ပို့ရန် နှိပ်ပါ။';

  @override
  String get nameTitle => 'သင့်နာမည် ဘယ်လိုခေါ်ပါသလဲ။';

  @override
  String get firstName => 'အမည်';

  @override
  String get lastName => 'မျိုးနွယ်အမည်';

  @override
  String get nameRequired => 'အမည် ထည့်ရန်လိုပါသည်';

  @override
  String get nameInvalid => 'အက္ခရာနှင့် နေရာလွတ်သာ အသုံးပြုပါ';

  @override
  String get dobTitle => 'မွေးသက္ကရာဇ် ထည့်ပါ';

  @override
  String get dobInvalid => 'မှန်ကန်သော ရက်စွဲ ထည့်ပါ';

  @override
  String get dobFuture => 'အနာဂတ်ရက်စွဲ မဖြစ်ရပါ';

  @override
  String dobTooYoung(int age) {
    return 'အသက် အနည်းဆုံး $age နှစ် ရှိရပါမည်';
  }

  @override
  String get welcomeTitle => 'J’Donuts မှ ကြိုဆိုပါသည်';

  @override
  String get letsExplore => 'စတင်ကြည့်ရှုပါ';

  @override
  String get offlineBanner =>
      'အင်တာနက် မရှိပါ။ သိမ်းထားသော အချက်အလက်များကို ပြသနေသည်။';

  @override
  String get addToCart => 'ခြင်းထဲထည့်ရန်';

  @override
  String get whatsThis => 'ဒါဘာလဲ။';

  @override
  String get logOut => 'ထွက်ရန်';

  @override
  String get resend => 'ထပ်ပို့ရန်';

  @override
  String resendIn(String time) {
    return '$time တွင် ထပ်ပို့ရန်';
  }

  @override
  String get month => 'လ';

  @override
  String get day => 'ရက်';

  @override
  String get year => 'နှစ်';

  @override
  String get somethingWentWrong => 'အမှားတစ်ခု ဖြစ်ပွားခဲ့သည်။ ထပ်ကြိုးစားပါ။';

  @override
  String get home => 'ပင်မ';

  @override
  String get rewards => 'ဆုလက်ဆောင်';

  @override
  String get settings => 'ဆက်တင်';

  @override
  String get settingsLanguage => 'အက်ပ် ဘာသာစကား';

  @override
  String get accountProfile => 'သင့်အကောင့်';

  @override
  String get menu => 'မီနူး';

  @override
  String get seasonal => 'ရာသီအထူး';

  @override
  String get popular => 'လူကြိုက်များ';

  @override
  String get orderAgain => 'ထပ်မှာရန်';

  @override
  String get shopsNearYou => 'အနီးရှိ J’Donut ဆိုင်များ';

  @override
  String get newLabel => 'အသစ်';

  @override
  String get quantity => 'အရေအတွက်';

  @override
  String get increaseQuantity => 'အရေအတွက် တိုးရန်';

  @override
  String get decreaseQuantity => 'အရေအတွက် လျှော့ရန်';

  @override
  String get cartAdded => 'ခြင်းထဲ ထည့်ပြီးပါပြီ';

  @override
  String get noItems => 'ပြစရာ မရှိသေးပါ';

  @override
  String get earn => 'ရယူရန်';

  @override
  String get gift => 'လက်ဆောင်';

  @override
  String get eatMore => 'စားလေလေ ရလေလေ';

  @override
  String get points => 'အမှတ်';

  @override
  String get pointsToNext => 'နောက်အဆင့်သို့ လိုအပ်သောအမှတ်';

  @override
  String get comingSoon => 'မကြာမီလာမည်';

  @override
  String get retry => 'ထပ်ကြိုးစားရန်';

  @override
  String get back => 'နောက်သို့';

  @override
  String discount(int percent) {
    return '$percent% လျှော့';
  }

  @override
  String rewardCount(int count) {
    return 'ဆုလက်ဆောင် ($count)';
  }

  @override
  String get phoneLabel => 'ဖုန်းနံပါတ်';

  @override
  String get codeLabel => 'အတည်ပြုကုဒ်';

  @override
  String continueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get close => 'ပိတ်ရန်';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get facebook => 'Facebook';

  @override
  String get termsOfUse => 'အသုံးပြုမှုစည်းမျဉ်းများ';

  @override
  String get privacyPolicy => 'ကိုယ်ရေးအချက်အလက် မူဝါဒ';

  @override
  String get silver => 'ငွေအဆင့်';

  @override
  String get gold => 'ရွှေအဆင့်';

  @override
  String get platinum => 'ပလက်တီနမ်အဆင့်';

  @override
  String get currentTier => 'လက်ရှိအဆင့်';

  @override
  String get rewardsTitle => 'ဂျေဒိုးနပ် ဆုလက်ဆောင်များ';

  @override
  String get rewardTotalPoints => 'စုစုပေါင်း အမှတ်များ';

  @override
  String get rewardTierUpcoming => 'မကြာမီ ဤအဆင့်သို့ ရောက်ပါမည်';

  @override
  String rewardTierRemaining(String points, String tier) {
    return '$tier အဆင့်သို့ ရောက်ရန် $points မှတ် လိုပါသည်';
  }

  @override
  String get wallet => 'ပိုက်ဆံအိတ်';

  @override
  String tierProgress(String amount) {
    return 'နောက်အဆင့်သို့ $amount မှတ် လိုအပ်သည်';
  }

  @override
  String nearbyShopsCount(int count) {
    return 'သင့်အနီးတွင် J’Donut ဆိုင် $count ဆိုင်ရှိသည်။';
  }

  @override
  String get exploreNow => 'ကြည့်ရှုရန်';

  @override
  String get orderOnline => 'အွန်လိုင်း မှာယူရန်';

  @override
  String get seasonalPromotions => 'ရာသီအလိုက် အထူးအစီအစဉ်များ';

  @override
  String get seasonalHomeTitle => 'ရာသီအထူး💕';

  @override
  String get popularHomeTitle => 'လူကြိုက်များ 🔥';

  @override
  String get seasonalCatalogTitle => 'ရာသီအထူး';

  @override
  String get popularCatalogTitle => 'လူကြိုက်များ';

  @override
  String get catalogSearch => 'ရှာဖွေရန်';

  @override
  String catalogPrice(String amount) {
    return '$amount ကျပ်';
  }
}
