let getValidLiveStatusRecord: unknown => Null.t<LexiconBindings.liveStatusRecord>
let getLiveLinkFromStatusRecord: unknown => string
let displayDuration: (Bindings.Lingui.i18n, float) => string
type serviceNames = {names: array<string>, formatted: string}
let getLiveServiceNames: Set.t<string> => serviceNames
let getLiveNowHost: string => string
let isAllowedLiveNowHost: (string, Set.t<string>) => bool
let isStatusStillActive: option<string> => bool
