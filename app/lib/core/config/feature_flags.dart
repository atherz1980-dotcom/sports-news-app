abstract final class FeatureFlags {
  static const bool enableFcm = bool.fromEnvironment(
    'ENABLE_FCM',
    defaultValue: false,
  );
}
