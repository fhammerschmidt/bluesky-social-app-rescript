// Host-neutral Sentry scope bindings; the app chooses its platform SDK.
type t
type client
type options = {enabled?: bool}
@send external getOptions: client => options = "getOptions"
@send external setFingerprint: (t, array<string>) => unit = "setFingerprint"
@send external setTags: (t, dict<string>) => unit = "setTags"
@send external setExtras: (t, 'extras) => unit = "setExtras"
@send external captureMessage: (t, string, [#warning | #error | #info]) => unit = "captureMessage"

type event = {
  event_id: option<string>,
  timestamp: option<float>,
  platform: option<string>,
  level: option<string>,
  message: option<string>,
  fingerprint: option<array<string>>,
  release: option<string>,
  dist: option<string>,
  environment: option<string>,
  tags: Nullable.t<dict<unknown>>,
  extra: Nullable.t<dict<unknown>>,
}

@send external addEventProcessor: (t, event => 'projected) => unit = "addEventProcessor"
