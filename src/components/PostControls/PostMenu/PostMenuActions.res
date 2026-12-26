module Profile = ProfileModeration
module PostView = RescriptAtproto.PostView

type translator = Lingui.descriptor => string
type queue = unit => promise<unknown>

type metricContext = {
  analytics: PostUi.analytics,
  postUri: string,
  postAuthor: Profile.view,
  logContext: BookmarkButton.logContext,
  feedFeedback: FeedFeedback.state,
}

type metricData = {
  uri: string,
  authorDid: string,
  logContext: BookmarkButton.logContext,
  feedDescriptor: Nullable.t<string>,
}

@send external metric: (PostUi.analytics, string, metricData) => unknown = "metric"

let postMetric = (context, event) =>
  metric(
    context.analytics,
    event,
    {
      uri: context.postUri,
      authorDid: Profile.did(context.postAuthor),
      logContext: context.logContext,
      feedDescriptor: context.feedFeedback.feedDescriptor,
    },
  )->ignore

type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, {"message": JsPromise.reason}) => unknown = "error"
@send external logSafeError: (logger, string, {"safeMessage": unknown}) => unknown = "error"

@send
external sendUnspecced: (FeedFeedback.itemFeedback, FeedFeedback.unspeccedPayload) => unknown =
  "sendUnspecced"

let toast = text => RescriptUi.Toast.showDefault(React.string(text))
let errorToast = text => RescriptUi.Toast.showRaw(JsValue.toUnknown(text), {kind: #error})

let abortError = reason => {
  let name = if reason === JsPromise.Null || reason === JsPromise.Undefined {
    Nullable.undefined
  } else {
    JsPromise.rawName(reason)
  }
  name === Nullable.make("AbortError")
}

type account = {did: string, handle: string}
type routeParams = {name: string, rkey: string}
type route = {name: string, params: routeParams}

@module("#/lib/routes/helpers")
external getCurrentRoute: ReactNavigation.state => route = "getCurrentRoute"

type deleteInput = {uri: string}

let makeDelete = (
  translate: translator,
  deletePost: deleteInput => promise<unknown>,
  postUri,
  navigation,
  currentAccount: Nullable.t<account>,
  isAuthor,
  postAuthor,
  href,
) =>
  () => {
    deletePost({uri: postUri})
    ->JsPromise.thenWithRejection(
      _ => {
        toast(translate(Lingui.msg({message: "Post deleted", context: "toast"})))
        let route = getCurrentRoute(ReactNavigation.getState(navigation))
        if route.name == "PostThread" {
          let params = route.params
          switch currentAccount {
          | Nullable.Value(account)
            if isAuthor && (params.name == account.handle || params.name == account.did) =>
            let currentHref = ComposerEmbedUi.makePostLink(postAuthor, #post, params.rkey)
            if currentHref == href && ReactNavigation.canGoBack(navigation) {
              ReactNavigation.goBack(navigation)
            }
          | _ => ()
          }
        }
      },
      error => {
        logError(logger, "Failed to delete post", {"message": error})->ignore
        errorToast(translate(Lingui.msg({message: "Failed to delete post, please try again"})))
      },
    )
    ->ignore
  }

let makeThreadMute = (
  context,
  translate: translator,
  isThreadMuted,
  muteThread: queue,
  unmuteThread: queue,
) =>
  () =>
    NativeControl.tryCatchSync(
      () => {
        if isThreadMuted {
          unmuteThread()->ignore
          postMetric(context, "post:unmute")
          toast(
            translate(Lingui.msg({message: "You will now receive notifications for this thread"})),
          )
        } else {
          muteThread()->ignore
          postMetric(context, "post:mute")
          toast(
            translate(
              Lingui.msg({message: "You will no longer receive notifications for this thread"}),
            ),
          )
        }
      },
      error => {
        if !abortError(error) {
          logError(logger, "Failed to toggle thread mute", {"message": error})->ignore
          errorToast(
            translate(Lingui.msg({message: "Failed to toggle thread mute, please try again"})),
          )
        }
      },
    )

type quoteEmbed = {uri: RescriptAtproto.AtUri.uriString, isDetached: bool, isOwnedByViewer: bool}

type quoteInput = {
  post: PostView.t,
  quoteUri: RescriptAtproto.AtUri.uriString,
  action: [#detach | #reattach],
}

let makeQuoteToggle = (
  translate: translator,
  post,
  quoteEmbed: Nullable.t<quoteEmbed>,
  toggle: quoteInput => promise<unknown>,
) =>
  NativeControl.createSelectedAwaitGuard(() => {
    if !JsValue.isTruthy(quoteEmbed) {
      None
    } else {
      let quote = Nullable.getUnsafe(quoteEmbed)
      let action: [#detach | #reattach] = quote.isDetached ? #reattach : #detach
      Some({
        start: () =>
          toggle({post, quoteUri: quote.uri, action: quote.isDetached ? #reattach : #detach}),
        onSuccess: () =>
          toast(
            action == #detach
              ? translate(Lingui.msg({message: "Quote post was successfully detached"}))
              : translate(Lingui.msg({message: "Quote post was re-attached"})),
          ),
        onFailure: error => {
          toast(
            translate(Lingui.msg({message: "Updating quote attachment failed", context: "toast"})),
          )
          logSafeError(
            logger,
            `Failed to ${(action :> string)} quote`,
            {"safeMessage": JsPromise.rawMessage(error)},
          )->ignore
        },
      })
    }
  })

@module("#/state/queries/threadgate") @instanceOf("MaxHiddenRepliesError")
type maxHiddenRepliesError = private JsError.t

@module("#/state/queries/threadgate") @instanceOf("InvalidInteractionSettingsError")
type invalidInteractionSettingsError = private JsError.t

module ErrorView = {
  @@warning("-37")

  @unboxed
  type reason =
    | MaxHidden(maxHiddenRepliesError)
    | InvalidSettings(invalidInteractionSettingsError)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  external fromRaw: JsPromise.reason => reason = "%identity"
}

@module("#/state/queries/threadgate") external maxHiddenReplies: float = "MAX_HIDDEN_REPLIES"

// The literal argument name is used as the existing catalog's plural placeholder.
@inline(never)
let maxHiddenMessage = \"MAX_HIDDEN_REPLIES" =>
  Lingui.pluralOtherText(\"MAX_HIDDEN_REPLIES", {other: "You can hide a maximum of # replies."})

type replyInput = {postUri: string, replyUri: string, action: [#hide | #show]}

let makeReplyToggle = (
  translate: translator,
  analytics,
  rootUri,
  postUri,
  canHideReplyForEveryone,
  isReplyHiddenByThreadgate,
  toggle: replyInput => promise<unknown>,
) =>
  NativeControl.createSelectedAwaitGuard(() => {
    if !canHideReplyForEveryone {
      None
    } else {
      let action: [#hide | #show] = isReplyHiddenByThreadgate ? #show : #hide
      let isHide = action == #hide
      Some({
        start: () => toggle({postUri: rootUri, replyUri: postUri, action}),
        onSuccess: () => {
          if isHide {
            PostUi.metric(analytics, "thread:click:hideReplyForEveryone", dict{})
          }
          toast(
            isHide
              ? translate(Lingui.msg({message: "Reply was successfully hidden"}))
              : translate(Lingui.msg({message: "Reply visibility updated", context: "toast"})),
          )
        },
        onFailure: error =>
          switch ErrorView.fromRaw(error) {
          | ErrorView.MaxHidden(_) => toast(maxHiddenMessage(maxHiddenReplies))
          | InvalidSettings(_) =>
            toast(
              translate(Lingui.msg({message: "Invalid interaction settings.", context: "toast"})),
            )
          | _ =>
            toast(
              translate(
                Lingui.msg({message: "Updating reply visibility failed", context: "toast"}),
              ),
            )
            logSafeError(
              logger,
              `Failed to ${(action :> string)} reply`,
              {"safeMessage": JsPromise.rawMessage(error)},
            )->ignore
          },
      })
    }
  })

let accountFailure = (translate: translator, error, message) => {
  if !abortError(error) {
    logError(logger, message, {"message": error})->ignore
    errorToast(
      translate(Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(error))}`),
    )
  }
}

let makeBlock = (context, translate: translator, feedItem, queueBlock: queue) =>
  NativeControl.createSelectedAwaitGuardAfter(() => Some({
    start: () => queueBlock(),
    onSuccess: () => {
      sendUnspecced(feedItem, FeedFeedback.BlockAuthor({}))->ignore
      toast(translate(Lingui.msg({message: "Account blocked", context: "toast"})))
    },
    onFailure: error => accountFailure(translate, error, "Failed to block account"),
    after: () => postMetric(context, "postMenu:blockAccount"),
  }))

@get external muted: Profile.viewer => Nullable.t<bool> = "muted"

let makeMute = (context, translate: translator, feedItem, queueMute: queue, queueUnmute: queue) =>
  NativeControl.createSelectedAwaitGuardAfter(() => {
    let isMuted = switch Profile.viewer(context.postAuthor) {
    | Nullable.Value(viewer) => JsValue.isTruthy(muted(viewer))
    | _ => false
    }
    Some({
      start: () =>
        if isMuted {
          queueUnmute()
        } else {
          queueMute()
        },
      onSuccess: () => {
        sendUnspecced(
          feedItem,
          isMuted ? FeedFeedback.UnmuteAuthor({}) : FeedFeedback.MuteAuthor({}),
        )->ignore
        toast(
          isMuted
            ? translate(Lingui.msg({message: "Account unmuted", context: "toast"}))
            : translate(Lingui.msg({message: "Account muted", context: "toast"})),
        )
      },
      onFailure: error =>
        accountFailure(
          translate,
          error,
          isMuted ? "Failed to unmute account" : "Failed to mute account",
        ),
      after: () => postMetric(context, isMuted ? "postMenu:unmuteAccount" : "postMenu:muteAccount"),
    })
  })
