type metricSource = {metric: 'a. (VideoTelemetry.event, 'a) => unit}
let needsProbe: Bindings.ExpoImagePicker.asset => bool

let mergeProbe: (
  Bindings.ExpoImagePicker.asset,
  Bindings.ExpoImagePicker.asset,
) => Bindings.ExpoImagePicker.asset

let startSelected: (
  Bindings.ExpoImagePicker.asset,
  string,
  metricSource,
  ComposerDraftTypes.action => unknown,
  RescriptAtproto.Client.t,
  string,
  Bindings.Lingui.i18n,
) => unit

let startRestored: (
  Bindings.ExpoImagePicker.asset,
  string,
  ComposerSession.restoredVideo,
  metricSource,
  ComposerDraftTypes.action => unknown,
  RescriptAtproto.Client.t,
  string,
  Bindings.Lingui.i18n,
) => unit
