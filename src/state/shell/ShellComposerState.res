module Post = RescriptAtproto.PostView

type postRef = {
  uri: string,
  cid: string,
  text: string,
  langs?: array<string>,
  author: ProfileModeration.view,
  embed?: LexiconBindings.viewEmbed,
  moderation?: ProfileModeration.decision,
}

type imageUri = {uri: string, width: float, height: float, altText?: string}
type videoUri = {uri: string, width: float, height: float}

type options = {
  replyTo?: postRef,
  onPost?: option<string> => unit,
  onPostSuccess?: option<ComposerCompletion.successData> => unit,
  quote?: Post.t,
  quoteUri?: string,
  mention?: string,
  text?: string,
  topic?: ComposerDraftTypes.topic,
  imageUris?: array<imageUri>,
  videoUri?: videoUri,
  openGallery?: bool,
  logContext?: ComposerSession.logContext,
  editPost?: Post.t,
}

type controls = {openComposer: options => unit, closeComposer: unit => bool}
let stateContext = React.createContext((None: option<options>))
ReactState.setContextDisplayName(stateContext, "ComposerStateContext")
let controlsContext = React.createContext({openComposer: _ => (), closeComposer: () => false})
ReactState.setContextDisplayName(controlsContext, "ComposerControlsContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module ControlsProvider = {
  let make = React.Context.provider(controlsContext)
}

let schedulePurge = callback =>
  if AppEnv.isNative {
    NativeApi.requestIdleCallback(callback)
  } else {
    NativeView.requestAnimationFrame(callback)
  }

let cancelPurge = id =>
  if AppEnv.isNative {
    NativeApi.cancelIdleCallback(id)
  } else {
    NativeView.cancelAnimationFrame(id)
  }

@module("#/state/gallery")
external purgeTemporaryImageFiles: unit => unit = "purgeTemporaryImageFiles"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

let quoteCache = (queryClient, quote) =>
  switch UrlHelpers.postUriToRelativePath(Post.uri(quote), Nullable.undefined) {
  | Some(path) =>
    let appUrl = UrlHelpers.toBskyAppUrl(path)
    let entry: ResolveApiTypes.postRecord = {
      tag: #record,
      kind: #post,
      record: {cid: Post.cid(quote), uri: Post.uri(quote)},
      view: quote,
    }
    ResolveLink.precacheResolveLinkQuery(queryClient, appUrl, entry)
  | None => ()
  }

let blockedAuthor = (opts: options) => {
  let author = switch opts.replyTo {
  | Some(reply) => Some(reply.author)
  | None => opts.quote->Option.map(PostModeration.author)
  }
  switch author->Option.flatMap(author => ProfileModeration.viewer(author)->Nullable.toOption) {
  | Some(viewer) =>
    JsValue.isTruthy(ProfileModeration.blocking(viewer)) ||
    JsValue.isTruthy(ProfileModeration.blockedBy(viewer)) ||
    JsValue.isTruthy(ProfileModeration.blockingByList(viewer))
  | None => false
  }
}

@react.component
let make = (~children) => {
  let {translate} = Lingui.useLingui()
  let (state, setState) = React.useState(() => None)
  let queryClient = ReactQuery.useQueryClient()
  let pendingPurge = React.useRef(None)
  let cancelPendingPurge = () =>
    switch pendingPurge.current {
    | Some(id) =>
      cancelPurge(id)
      pendingPurge.current = None
    | None => ()
    }
  React.useEffect0(() => Some(() => pendingPurge.current->Option.forEach(cancelPurge)))
  let openComposer = useNonReactiveCallback(opts => {
    opts.quote->Option.forEach(quote => quoteCache(queryClient, quote))
    if blockedAuthor(opts) {
      RescriptUi.Toast.showText(
        translate(Lingui.msgTag`Cannot interact with a blocked user`),
        {kind: #warning},
      )
    } else {
      // A scheduled purge must not remove files from a newly opened composer.
      cancelPendingPurge()
      setState(previous => previous->Option.orElse(Some(opts)))
    }
  })
  let closeComposer = useNonReactiveCallback(() =>
    switch state {
    | None => false
    | Some(_) =>
      setState(_ => None)
      cancelPendingPurge()
      pendingPurge.current = Some(
        schedulePurge(() => {
          pendingPurge.current = None
          purgeTemporaryImageFiles()
          // Cached media references become invalid when temporary images are removed.
          ReactQuery.removeQueries(queryClient, {queryKey: [ResolveLink.\"RQKEY_LINK_ROOT"]})
          ReactQuery.removeQueries(queryClient, {queryKey: [ResolveLink.\"RQKEY_GIF_ROOT"]})
        }),
      )
      true
    }
  )
  let api = React.useMemo2(() => {openComposer, closeComposer}, (openComposer, closeComposer))
  <StateProvider value=state>
    <ControlsProvider value=api>{children}</ControlsProvider>
  </StateProvider>
}

let \"Provider" = make
let useComposerState = () => React.useContext(stateContext)
type closeControls = {closeComposer: unit => bool}

let useComposerControls = () => {
  let {closeComposer} = React.useContext(controlsContext)
  React.useMemo1((): closeControls => {closeComposer: closeComposer}, [closeComposer])
}

type openControls = {openComposer: options => unit}

let useOpenComposer = () => {
  let {openComposer} = React.useContext(controlsContext)
  React.useMemo1((): openControls => {openComposer: openComposer}, [openComposer])
}
