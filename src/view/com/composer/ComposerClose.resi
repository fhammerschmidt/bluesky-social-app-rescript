type analytics

let useDispatchPost: (
  ComposerDraftTypes.action => unknown,
  string,
) => ComposerDraftTypes.postAction => unit

let useClearVideo: (ComposerDraftTypes.action => unknown) => string => unit
let useClose: (unit => unit, VideoComposerUi.queryClient) => unit => unit
let useDiscard: (array<ComposerDraftTypes.post>, analytics, unit => unknown) => unit => unit
let useIsComposerEmpty: array<ComposerDraftTypes.post> => bool

let useClearComposer: (
  ComposerDraftTypes.action => unknown,
  Nullable.t<ComposerDraftTypes.interactionSettings>,
) => unit => unit

type viewStyles = {paddingTop: float, paddingBottom: float}
let useViewStyles: unit => viewStyles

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
