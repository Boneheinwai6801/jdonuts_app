abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const phone = '/register/phone';
  static const otp = '/register/otp';
  static const name = '/register/name';
  static const dob = '/register/dob';
  static const welcome = '/welcome';
  static const home = '/home';
  static const rewards = '/rewards';
  static const catalogSection = '/catalog/:section';
  static const product = '/product/:id';
  static String sectionPath(String section) => '/catalog/$section';
  static String productPath(String id) => '/product/$id';
}
