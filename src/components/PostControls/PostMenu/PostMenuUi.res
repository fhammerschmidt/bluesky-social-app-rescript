module PostView = RescriptAtproto.PostView

type session = {hasSession: bool, currentAccount: Nullable.t<PostMenuActions.account>}
@module("#/state/session") external useSession: unit => session = "useSession"
type languagePrefs = {primaryLanguage: string}
@module("#/state/preferences") external useLanguagePrefs: unit => languagePrefs = "useLanguagePrefs"
type hiddenPostsApi = {hidePost: PostMenuActions.deleteInput => unknown}

@module("#/state/preferences")
external useHiddenPosts: unit => Nullable.t<array<string>> = "useHiddenPosts"

@module("#/state/preferences")
external useHiddenPostsApi: unit => hiddenPostsApi = "useHiddenPostsApi"

type mutation<'input> = {mutateAsync: 'input => promise<unknown>, isPending: bool}

@module("#/state/queries/post")
external useDelete: unit => mutation<PostMenuActions.deleteInput> = "usePostDeleteMutation"

type pinInput = {postUri: string, postCid: string, action: [#pin | #unpin]}

@module("#/state/queries/pinned-post")
external usePin: unit => mutation<pinInput> = "usePinnedPostMutation"

@module("#/state/queries/postgate")
external useQuoteToggle: unit => mutation<PostMenuActions.quoteInput> =
  "useToggleQuoteDetachmentMutation"

@module("#/state/queries/threadgate")
external useReplyToggle: unit => mutation<PostMenuActions.replyInput> =
  "useToggleReplyVisibilityMutation"

@module("#/state/queries/post")
external useThreadMute: (
  PostView.t,
  string,
) => (bool, PostMenuActions.queue, PostMenuActions.queue) = "useThreadMuteMutationQueue"

@module("#/state/queries/profile")
external useBlock: ProfileModeration.view => (PostMenuActions.queue, PostMenuActions.queue) =
  "useProfileBlockMutationQueue"

@module("#/state/queries/profile")
external useMute: ProfileModeration.view => (PostMenuActions.queue, PostMenuActions.queue) =
  "useProfileMuteMutationQueue"

type quoteOptions = {viewerDid: string, post: PostView.t}

@module("#/state/queries/postgate/util")
external maybeQuote: quoteOptions => Nullable.t<PostMenuActions.quoteEmbed> =
  "getMaybeDetachedQuoteEmbed"

@get external pinned: PostView.viewer => Nullable.t<bool> = "pinned"
@get external muted: ProfileModeration.viewer => Nullable.t<bool> = "muted"

// The original translation state is a tagged runtime union, not independent flags.
@tag("status")
type translationState =
  | @as("idle") Idle({})
  | @as("loading") Loading({})
  | @as("success") Success({translatedText: string})
  | @as("error") Error({message: string})

type translationOptions = {key: string, forceGoogleTranslate: bool}

type translationInput = {
  text: string,
  expectedTargetLanguage: string,
  possibleSourceLanguages: array<string>,
}

type translation = {
  clearTranslation: unit => unit,
  translate: translationInput => promise<unit>,
  translationState: translationState,
}

@module("#/lib/translation")
external useTranslate: translationOptions => translation = "useTranslate"

@module("#/locale/helpers")
external getPostLanguageTags: PostView.t => array<string> = "getPostLanguageTags"

@module("#/lib/hooks/useOpenLink")
external useOpenLink: unit => string => promise<unknown> = "useOpenLink"

type composerParams = {editPost: PostView.t}
type composer = {openComposer: composerParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type dialogs = {mutedWordsDialogControl: BadgeUi.dialogControl}

@module("#/components/dialogs/Context")
external useGlobalDialogs: unit => dialogs = "useGlobalDialogsControlContext"

type reportControl

@module("#/components/moderation/ReportDialog")
external useReportDialogControl: unit => reportControl = "useReportDialogControl"

@send external openReport: reportControl => unit = "open"
type interactionSettings = {postUri: string, rootPostUri: string}

@module("#/components/dialogs/PostInteractionSettingsDialog")
external usePrefetchPostInteractionSettings: interactionSettings => unit => promise<unit> =
  "usePrefetchPostInteractionSettings"

@module("#/lib/constants") external discoverDebugDids: dict<bool> = "DISCOVER_DEBUG_DIDS"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"
type hoverCallbacks = {onHoverIn?: unit => promise<unit>, onPressIn?: unit => promise<unit>}
@module("#/env") external isWeb: bool = "IS_WEB"
@obj external hoverPrefetch: (~onHoverIn: unit => promise<unit>) => hoverCallbacks = ""
@obj external pressPrefetch: (~onPressIn: unit => promise<unit>) => hoverCallbacks = ""

module Item = {
  type props<'result> = {
    testID: string,
    label: string,
    disabled?: bool,
    onPress: unit => 'result,
    children: React.element,
    onHoverIn?: unit => promise<unit>,
    onPressIn?: unit => promise<unit>,
  }

  @module("#/components/Menu") external make: React.component<props<'result>> = "Item"
}

module ReportDialog = {
  type reportResult = {reason: string}

  type props = {
    control: reportControl,
    showSuccessToast: bool,
    subject: PostView.t,
    onAfterSubmit: reportResult => unit,
  }

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

module InteractionSettingsDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    postUri: string,
    rootPostUri: string,
    initialThreadgateView: Nullable.t<PostPresentationUi.threadgateView>,
  }

  @module("#/components/dialogs/PostInteractionSettingsDialog")
  external make: React.component<props> = "PostInteractionSettingsDialog"
}

module BlockDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    profile: ProfileModeration.view,
    onBlock: unit => promise<unit>,
  }

  @module("#/components/moderation/BlockDialog")
  external make: React.component<props> = "BlockDialog"
}

@send
external sendUnspecced: (FeedFeedback.itemFeedback, FeedFeedback.unspeccedPayload) => unknown =
  "sendUnspecced"

@get external feedContext: FeedFeedback.feedItem => Nullable.t<string> = "feedContext"

@obj
external feedbackInteraction: (
  ~item: string,
  ~feedContext: Nullable.t<string>,
) => FeedFeedbackQueue.interaction = ""

@obj
external prefetchStart: (
  ~testID: string,
  ~label: string,
  ~onPress: unit => unit,
) => Item.props<unit> = ""

type menuChildren = {children: React.element}
@get external hasSession: session => bool = "hasSession"
@get external currentAccount: session => Nullable.t<PostMenuActions.account> = "currentAccount"
@get external mutateAsync: mutation<'input> => 'input => promise<unknown> = "mutateAsync"
@get external isPending: mutation<'input> => bool = "isPending"
@get external clearTranslation: translation => unit => unit = "clearTranslation"
@get external translate: translation => translationInput => promise<unit> = "translate"
@get external translationState: translation => translationState = "translationState"
// The menu accepts void and promise-returning callbacks. This is a return-type
// widening only; keep the exact original native function and Promise identity.
external rawAction: (unit => 'result) => unit => unknown = "%identity"
