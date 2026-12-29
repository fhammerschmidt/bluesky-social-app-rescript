type restoredVideo = DraftRestore.restoredVideo

type analytics = ComposerClose.analytics

let useLoadDraft: (
  ComposerDraftTypes.action => unit,
  (string, restoredVideo) => promise<unit>,
  analytics,
  Null.t<string> => unit,
) => DraftTypes.summary => promise<unit>

let useInitVideo: (
  Nullable.t<ComposerDraftTypes.initialVideo>,
  string,
  (string, ExpoImagePicker.asset) => promise<unit>,
) => unit

type logContext = [#Fab | #PostReply | #QuotePost | #ProfileFeed | #Deeplink | #Hashtag | #Other]

let useComposerOpen: (
  analytics,
  Nullable.t<logContext>,
  option<ComposerDraftTypes.postRef>,
  option<RescriptAtproto.PostView.t>,
  option<string>,
) => unit

let confirmSkipEmpty: (React.ref<bool>, unit => promise<unit>) => unit => unit
let usePostPublish: (unit => promise<unit>) => SdkRichText.t => unit

let usePublishOnUpload: (
  array<ComposerDraftTypes.post>,
  unit => promise<unit>,
  bool,
  bool => unit,
) => unit
