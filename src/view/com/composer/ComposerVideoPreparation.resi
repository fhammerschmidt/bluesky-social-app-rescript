type metricSource = {metric: 'a. (VideoTelemetry.event, 'a) => unit}
let needsProbe: ExpoImagePicker.asset => bool

let mergeProbe: (ExpoImagePicker.asset, ExpoImagePicker.asset) => ExpoImagePicker.asset

let startSelected: (
  ExpoImagePicker.asset,
  string,
  metricSource,
  ComposerDraftTypes.action => unknown,
  RescriptAtproto.Client.t,
  string,
  Lingui.i18n,
) => unit

let startRestored: (
  ExpoImagePicker.asset,
  string,
  ComposerSession.restoredVideo,
  metricSource,
  ComposerDraftTypes.action => unknown,
  RescriptAtproto.Client.t,
  string,
  Lingui.i18n,
) => unit
