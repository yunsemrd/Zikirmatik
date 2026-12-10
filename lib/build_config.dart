/// F-Droid derlemesinde `--dart-define=FDROID=true` verildiğinde `true` olur.
///
/// F-Droid sürümünde uygulama içi güncelleyici gösterilmez; güncellemeler
/// F-Droid tarafından dağıtılır.
const bool fdroidDerlemesi = bool.fromEnvironment('FDROID');
