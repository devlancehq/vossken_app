/// The full version, such as 1.2.0-beta.1. A release build gets it from its tag.
const appVersion = String.fromEnvironment(
  'VOSSKEN_VERSION',
  defaultValue: 'dev',
);
