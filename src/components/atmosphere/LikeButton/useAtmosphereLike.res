module Client = RescriptAtproto.Client
module AtUri = RescriptAtproto.AtUri

type kind = [#recommend | #favorite | #subscribe]
type actionSource = [#card | #cardMenu]

type viewer = {
  like: Nullable.t<AtUri.uriString>,
  knownLikers?: array<ProfileModeration.view>,
  knownLikerCount?: float,
}

type view = {
  title: Nullable.t<string>,
  likeCount: Nullable.t<float>,
  viewer: Nullable.t<viewer>,
  associatedRefs: Nullable.t<array<PublicationUtils.strongRef>>,
}

type subscriptionViewer = {subscription: Nullable.t<AtUri.uriString>}

@get
external publicationViewer: AtmosphereContent.publicationView => Nullable.t<subscriptionViewer> =
  "viewer"

@get
external publicationCount: AtmosphereContent.publicationView => Nullable.t<float> =
  "subscriptionCount"

@get
external publicationRefs: AtmosphereContent.publicationView => Nullable.t<
  array<PublicationUtils.strongRef>,
> = "associatedRefs"

// The generated article and gallery schemas have the same optional like view.
external articleView: AtmosphereContent.articleView => view = "%identity"
external galleryView: AtmosphereContent.galleryView => view = "%identity"

@tag("kind")
type welcomeSubject =
  | @as("recommend") Recommend({view: AtmosphereContent.articleView})
  | @as("favorite") Favorite({view: AtmosphereContent.galleryView})
  | @as("subscribe") Subscribe({view: AtmosphereContent.publicationView})

type welcome = {subject: option<welcomeSubject>}
type firstActionWelcome = {onCreate: welcomeSubject => unit}

@module("#/components/atmosphere/dialogs/AtmosphereFirstActionWelcomeDialog")
external useAtmosphereFirstActionWelcome: unit => firstActionWelcome =
  "useAtmosphereFirstActionWelcome"

let toSubscribableView = (publication: AtmosphereContent.publicationView): view => {
  title: Nullable.make(publication.title),
  likeCount: publicationCount(publication),
  viewer: switch publicationViewer(publication) {
  | Nullable.Value(v) => Nullable.make({like: v.subscription})
  | Null => Nullable.null
  | Undefined => Nullable.undefined
  },
  associatedRefs: publicationRefs(publication),
}

type recommendRecord = {document: string, createdAt: string}
type favoriteRecord = {subject: string, createdAt: string}
type subscriptionRecord = {publication: string, createdAt: string}

@module("#/lexicons") @scope(("site", "standard", "graph"))
external recommend: Client.recordSchema<recommendRecord> = "recommend"

@module("#/lexicons") @scope(("social", "grain"))
external favorite: Client.recordSchema<favoriteRecord> = "favorite"

@module("#/lexicons") @scope(("site", "standard", "graph"))
external subscription: Client.recordSchema<subscriptionRecord> = "subscription"

let subjectCollection = kind =>
  switch kind {
  | #recommend => AtmosphereRecordIdentity.collectionForKind(#article)
  | #favorite => AtmosphereRecordIdentity.collectionForKind(#gallery)
  | #subscribe => AtmosphereRecordIdentity.collectionForKind(#publication)
  }

let create = (kind, client, repo, subject) => {
  let createdAt = RescriptAtproto.Syntax.toDatetimeString(Date.make())
  switch kind {
  | #recommend => Client.create(client, recommend, {document: subject, createdAt}, {repo: repo})
  | #favorite => Client.create(client, favorite, {subject, createdAt}, {repo: repo})
  | #subscribe =>
    Client.create(client, subscription, {publication: subject, createdAt}, {repo: repo})
  }
}

let delete = (kind, client, repo, rkey) =>
  switch kind {
  | #recommend => Client.delete(client, recommend, {repo, rkey})
  | #favorite => Client.delete(client, favorite, {repo, rkey})
  | #subscribe => Client.delete(client, subscription, {repo, rkey})
  }

type like = Unliked | Pending | Saved(AtUri.uriString)
type shadow = {like: like, baseLike: Nullable.t<AtUri.uriString>}
let shadows: Map.t<string, shadow> = Map.make()
let emitter = EventEmitter3.make()

let serverLike = (view: view) =>
  view.viewer->Nullable.toOption->Option.mapOr(Nullable.undefined, v => v.like)

let updateShadow = (key, like, view) => {
  shadows->Map.set(key, {like, baseLike: serverLike(view)})
  EventEmitter3.emitEmpty(emitter, key)->ignore
}

let useLikeState = (view: view, kind) => {
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let collection = subjectCollection(kind)
  let subjectUri =
    view.associatedRefs
    ->Nullable.toOption
    ->Option.flatMap(refs =>
      refs->Array.find(r => AtUri.make(r.uri)->AtUri.collection === collection)
    )
    ->Option.map(r => r.uri)
  let did = currentAccount->Option.map(account => account.did)
  let key = switch (did, subjectUri) {
  | (Some(did), Some(subjectUri)) => Some(did ++ ":" ++ subjectUri)
  | _ => None
  }
  let shadow = React.useSyncExternalStore(
    ~subscribe=onChange =>
      switch key {
      | Some(key) =>
        EventEmitter3.addListener(emitter, key, onChange)->ignore
        () => EventEmitter3.removeListener(emitter, key, onChange)->ignore
      | None => () => ()
      },
    ~getSnapshot=() => key->Option.flatMap(key => shadows->Map.get(key)),
  )
  let server = serverLike(view)
  let serverCount = view.likeCount->Nullable.getOr(0.0)
  let baseline = server->Nullable.toOption->Option.mapOr(Unliked, uri => Saved(uri))
  let (like, likeCount) = switch shadow {
  | Some(shadow) if shadow.baseLike === server =>
    let liked = shadow.like === Unliked ? 0.0 : 1.0
    let wasLiked = JsValue.isTruthy(server) ? 1.0 : 0.0
    (shadow.like, Math.max(0.0, serverCount + liked - wasLiked))
  | _ => (baseline, serverCount)
  }
  (did, subjectUri, key, like, likeCount)
}

let useAtmosphereLikeCount = (view, kind) => {
  let (_, _, _, _, likeCount) = useLikeState(view, kind)
  likeCount
}

type mutationQueue<'a> = {
  initialState: 'a,
  runMutation: ('a, bool) => promise<'a>,
  onSuccess: 'a => unit,
}

@module("#/lib/hooks/useToggleMutationQueue")
external useToggleMutationQueue: mutationQueue<'a> => bool => promise<'a> = "useToggleMutationQueue"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external tap: haptics => unknown = "tap"
type logInfo = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logInfo) => unit = "error"

let saved = like =>
  switch like {
  | Saved(uri) => Some(uri)
  | _ => None
  }

let update = (key, like, view) => key->Option.forEach(key => updateShadow(key, like, view))

let subscriptionToast = (translate, view, subscribed) => {
  let title = view.title->Nullable.toOption->Option.map(String.trim)
  let message = switch (subscribed, title) {
  | (true, Some(title)) if title !== "" =>
    translate(
      Lingui.msg({
        message: `Subscribed to ${title}`,
        context: "toast",
        comment: "{title} is the name of a publication, e.g. a blog.",
      }),
    )
  | (true, _) => translate(Lingui.msg({message: "Subscribed", context: "toast"}))
  | (false, Some(title)) if title !== "" =>
    translate(
      Lingui.msg({
        message: `Unsubscribed from ${title}`,
        context: "toast",
        comment: "{title} is the name of a publication, e.g. a blog.",
      }),
    )
  | (false, _) => translate(Lingui.msg({message: "Unsubscribed", context: "toast"}))
  }
  RescriptUi.Toast.showRaw(JsValue.toUnknown(message), {kind: #success})
}

let errorToast = (translate, kind) => {
  let message = switch kind {
  | #recommend =>
    translate(Lingui.msg({message: "Couldn’t update your recommendation", context: "toast"}))
  | #favorite =>
    translate(Lingui.msg({message: "Couldn’t update your favorite", context: "toast"}))
  | #subscribe =>
    translate(Lingui.msg({message: "Couldn’t update your subscription", context: "toast"}))
  }
  RescriptUi.Toast.showRaw(JsValue.toUnknown(message), {kind: #error})
}

type result = {canLike: bool, isLiked: bool, likeCount: float, toggle: unit => unit}

let useAtmosphereLike = (view, kind, source, welcome: welcome): result => {
  let {translate} = Lingui.useLingui()
  let pdsClient = ListQueryContext.usePdsClient()
  let haptics = useHaptics()
  let requireAuth = SessionAuth.useRequireAuth()
  let sendFeedback = AtmosphereFeedback.useAtmosphereFeedback()
  let logAction = AtmosphereMetricsContext.useLogContentAction()
  let firstActionWelcome = useAtmosphereFirstActionWelcome()
  let (did, subjectUri, key, like, likeCount) = useLikeState(view, kind)
  let queueToggle = useToggleMutationQueue({
    initialState: saved(like),
    runMutation: async (prevUri, shouldLike) =>
      switch (did, subjectUri, shouldLike, prevUri) {
      | (Some(did), Some(subjectUri), true, _) =>
        let res = await create(kind, pdsClient, did, subjectUri)
        Some(res.uri)
      | (Some(did), Some(_), false, Some(uri)) =>
        let _ = await delete(
          kind,
          pdsClient,
          did,
          AtUri.make(AtUri.uriStringToString(uri))->AtUri.rkey,
        )
        None
      | (Some(_), Some(_), false, None) => None
      | _ => prevUri
      },
    onSuccess: finalUri => update(key, finalUri->Option.mapOr(Unliked, uri => Saved(uri)), view),
  })
  let isLiked = like !== Unliked
  let canLike = Option.isSome(subjectUri) && (Option.isNone(did) || JsValue.isTruthy(view.viewer))
  let toggle = () => {
    if canLike {
      let run = NativeControl.createPreparedAwaitRecovery(
        () => {
          tap(haptics)->ignore
          logAction({kind, action: isLiked ? #remove : #add, source})
        },
        _ => None,
        (_, _) => (),
        _ => {
          if isLiked {
            update(key, Unliked, view)
          } else {
            update(key, Pending, view)
            welcome.subject->Option.forEach(firstActionWelcome.onCreate)
          }
          queueToggle(!isLiked)
        },
        (_, _) => {
          if !isLiked {
            sendFeedback->Option.forEach(feedback =>
              AtmosphereFeedback.sendEvent(feedback, None, "app.bsky.feed.defs#interactionLike")
            )
          }
          if kind === #subscribe {
            subscriptionToast(translate, view, !isLiked)
          }
        },
        (_, reason) => {
          let name = if reason === JsPromise.Null || reason === JsPromise.Undefined {
            Nullable.undefined
          } else {
            JsPromise.rawName(reason)
          }
          if name !== Nullable.make("AbortError") {
            if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
              logError("Failed to update Atmosphere " ++ (kind :> string), {safeMessage: reason})
            }
            errorToast(translate, kind)
          }
        },
      )
      requireAuth(run)->ignore
    }
  }
  {canLike, isLiked, likeCount, toggle}
}
