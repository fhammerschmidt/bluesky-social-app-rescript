type analytics = Analytics.baseContext

let useDispatchPost: (
  ComposerDraftTypes.action => unit,
  string,
) => ComposerDraftTypes.postAction => unit

let useClearVideo: (ComposerDraftTypes.action => unit) => string => unit
let useClose: (unit => 'a, ReactQuery.client) => unit => unit
let useDiscard: (array<ComposerDraftTypes.post>, analytics, unit => unit) => unit => unit
let useIsComposerEmpty: array<ComposerDraftTypes.post> => bool

let useClearComposer: (
  ComposerDraftTypes.action => unit,
  Nullable.t<ComposerDraftTypes.interactionSettings>,
) => unit => unit

let useViewStyles: unit => NativeStyle.t

let useCancel: (
  bool,
  React.ref<Nullable.t<ComposerTextInputUi.api>>,
  ComposerDraftTypes.state,
  unit => bool,
  BadgeUi.dialogControl,
  unit => unit,
) => unit => unit

let useCancelHandle: (
  option<React.ref<Null.t<ComposerLifecycle.cancelRef>>>,
  unit => unit,
  unit => bool,
) => unit
