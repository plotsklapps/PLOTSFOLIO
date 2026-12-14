import 'dart:js_interop';

@JS('__phTrackPage')
external void _phTrackPage(JSString path, JSString title, JSString propsJson);

@JS('__phTrackEvent')
external void _phTrackEvent(JSString eventName, JSString propsJson);

/// Emits a virtual cookieless `$pageview` via the `web/index.html` PostHog
/// bridge (fully compatible with both JS and Wasm web builds).
void jsTrackPage(String path, String title, String propsJson) {
  try {
    _phTrackPage(path.toJS, title.toJS, propsJson.toJS);
  } on Object {
    // Never let analytics interfere with UI execution (e.g. ad blockers).
  }
}

/// Emits a custom cookieless event via the `web/index.html` PostHog bridge.
void jsTrackEvent(String eventName, String propsJson) {
  try {
    _phTrackEvent(eventName.toJS, propsJson.toJS);
  } on Object {
    // Never let analytics interfere with UI execution (e.g. ad blockers).
  }
}
