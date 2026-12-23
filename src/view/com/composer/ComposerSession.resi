type restoredCaption = {lang: string, content: string}

type restoredVideo = {
  uri: string,
  altText: string,
  mimeType: string,
  localRefPath: string,
  captions: array<restoredCaption>,
}

type analytics = ComposerClose.analytics

let useLoadDraft: (
  ComposerDraftTypes.action => unknown,
  (string, restoredVideo) => unknown,
  analytics,
  string => unknown,
) => DraftTypes.summary => promise<unit>

let useInitVideo: (
  Nullable.t<Bindings.ExpoImagePicker.asset>,
  string,
  (string, Bindings.ExpoImagePicker.asset) => unknown,
) => unit

type logContext = [#Fab | #PostReply | #QuotePost | #ProfileFeed | #Deeplink | #Hashtag | #Other]

let useComposerOpen: (
  analytics,
  Nullable.t<logContext>,
  option<unknown>,
  option<unknown>,
  option<string>,
) => unit

let confirmSkipEmpty: (React.ref<bool>, unit => unknown) => unit => unit
let usePostPublish: (unit => unknown) => unit => unit

let usePublishOnUpload: (
  array<ComposerDraftTypes.post>,
  unit => unknown,
  bool,
  bool => unknown,
) => unit
