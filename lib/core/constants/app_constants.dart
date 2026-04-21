class AppConstants {
  AppConstants._();

  static const String appName = 'Memory Reel';
  static const String tagline = 'Your memories, cinematic.';

  // API
  static const String baseUrl = 'https://your-backend.railway.app';
  static const String apiVersion = '/api/v1';

  // Supabase
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Limits
  static const int freeReelsPerMonth = 2;
  static const int maxMediaItems = 20;
  static const int maxVideoSeconds = 60;

  // Storage keys
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyUserId = 'user_id';
  static const String keySubscriptionTier = 'subscription_tier';

  // RevenueCat
  static const String revenueCatApiKeyAndroid = 'YOUR_REVENUECAT_ANDROID_KEY';
  static const String revenueCatApiKeyIos = 'YOUR_REVENUECAT_IOS_KEY';
  static const String entitlementPro = 'pro';
}
