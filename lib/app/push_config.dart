/// Address of the free HUSS push gateway (the Cloudflare Worker in
/// `push_worker/`). Set it once you have deployed the worker, either here or
/// with `flutter run --dart-define=HUSS_PUSH_URL=https://...workers.dev`.
/// While it is empty the app still works; the other phone just only hears
/// HUSS while the app is open.
const hussPushUrl = String.fromEnvironment(
  'HUSS_PUSH_URL',
  defaultValue: 'https://huss-push.hussapp.workers.dev',
);
