module State = ComposerDraftTypes
module Client = RescriptAtproto.Client

type dispatch = State.action => unknown

type saveParams = {
  composerState: State.state,
  saveDraft: DraftQueries.saveInput => promise<DraftQueries.saveResult>,
  dispatch: dispatch,
  setError: string => unit,
  validateDraftTextOrError: unit => bool,
  getDraftSaveError: unknown => string,
}

type closeSaveParams = {
  ...saveParams,
  analytics: ComposerClose.analytics,
  onClose: unit => unit,
}

type afterSave = Stay | Close({analytics: ComposerClose.analytics, onClose: unit => unit})
type saving = {params: saveParams, after: afterSave, isNew: bool}
type errorLog = {error: JsPromise.reason}
type safeLog = {safeMessage: JsPromise.reason}

let save = NativeControl.createPreparedAwaitRecovery(
  context => context,
  _ => None,
  (_, _) => (),
  (context: saving) =>
    context.params.saveDraft({
      composerState: context.params.composerState,
      existingDraftId: ?context.params.composerState.draftId,
    }),
  (context, result) => {
    context.params.dispatch(State.MarkSaved({draftId: result.draftId}))->ignore
    switch context.after {
    | Stay => ()
    | Close({analytics, onClose}) =>
      ComposerLinkValidation.reportDraftSaved(
        analytics,
        context.params.composerState.thread.posts,
        context.isNew,
      )
      onClose()
    }
    ({DraftsButton.success: true}: DraftsButton.saveResult)
  },
  (context, error) => {
    switch context.after {
    | Close(_) =>
      Logger.logger.error(
        LoggerTypes.Text("Failed to save draft"),
        Some(({error: error}: errorLog)),
      )
    | Stay => ()
    }
    context.params.setError(context.params.getDraftSaveError(JsValue.toUnknown(error)))
    ({DraftsButton.success: false}: DraftsButton.saveResult)
  },
)

let saveCurrentDraft = async (params: saveParams) => {
  params.setError("")
  if params.validateDraftTextOrError() {
    await save({params, after: Stay, isNew: false})
  } else {
    ({DraftsButton.success: false}: DraftsButton.saveResult)
  }
}

let saveAndClose = async (params: closeSaveParams) => {
  params.setError("")
  if params.validateDraftTextOrError() {
    let _ = await save({
      params: (params :> saveParams),
      after: Close({analytics: params.analytics, onClose: params.onClose}),
      isNew: !JsValue.isTruthy(params.composerState.draftId),
    })
  }
}

// Existing application API until its actual implementation is ported.
type postOptions = {
  thread: State.thread,
  includeTopics: bool,
  replyTo: option<string>,
  onStateChange: string => unit,
  langs: array<string>,
  appviewClient: Client.t,
  chatClient: Client.t,
  pdsClient: Client.t,
}

type posted = {uris: array<string>}

@module("#/lib/api/index")
external post: (ReactQuery.client, postOptions) => promise<posted> = "post"

type publishParams = {
  analytics: ComposerClose.analytics,
  client: Client.t,
  chatClient: Client.t,
  pdsClient: Client.t,
  queryClient: ReactQuery.client,
  topicsEnabled: bool,
  canPost: bool,
  isPublishing: bool,
  isSavingDraft: bool,
  currentLanguages: array<string>,
  onClose: unit => unit,
  onPost: Nullable.t<option<string> => unknown>,
  onPostSuccess: Nullable.t<option<ComposerCompletion.successData> => unknown>,
  initQuote: Nullable.t<ComposerCompletion.quote>,
  replyTo: option<ShellComposerState.postRef>,
  languagePrefs: ComposerPublication.languagePrefs,
  navigation: ComposerCompletion.navigation,
  currentAccount: Nullable.t<ComposerCompletion.account>,
  composerState: State.state,
  cleanupPublishedDraft: ComposerPublication.cleanup => unknown,
  loadedDraftCreatedAt: Nullable.t<string>,
  emptyPostsPromptControl: BadgeUi.dialogControl,
  getFilteredThread: unit => ComposerValidation.filtered,
  linkQueries: array<ComposerLinkValidation.queryResult>,
  dispatch: dispatch,
  setPollQuestionErrorKey: (float => float) => unit,
  skipEmptyConfirmedRef: React.ref<bool>,
  setPublishOnUpload: bool => unit,
  setError: string => unit,
  setIsPublishing: bool => unit,
  setPublishingStage: string => unit,
  i18n: Lingui.i18n,
}

type publishedContext = {
  params: publishParams,
  filteredThread: State.thread,
  postUri: ref<option<string>>,
  successData: ref<option<ComposerCompletion.successData>>,
}

type observe = {context: publishedContext, uri: string}

// A failure to observe a successful write must not become a failed publish.
let observePublished = NativeControl.createPreparedAwaitRecovery(
  input => input,
  _ => None,
  (_, _) => (),
  (input: observe) => {
    Logger.logger.info("composer: waiting for app view", None)
    ComposerCompletion.waitForPublishedThread(
      input.context.params.client,
      input.uri,
      input.context.filteredThread.posts->Array.length->Int.toFloat,
    )
  },
  (input, posts) =>
    input.context.successData.contents = Some({
      replyToUri: input.context.params.replyTo->Option.map(post => post.uri),
      posts,
    }),
  (_, reason) =>
    Logger.logger.info(
      "composer: waiting for app view failed",
      Some(({safeMessage: reason}: safeLog)),
    ),
)

let submitPost = async (context: publishedContext) => {
  let params = context.params
  Logger.logger.info("composer: posting...", None)
  let result = await post(
    params.queryClient,
    {
      thread: context.filteredThread,
      includeTopics: params.topicsEnabled,
      replyTo: params.replyTo->Option.map(post => post.uri),
      onStateChange: params.setPublishingStage,
      langs: params.currentLanguages,
      appviewClient: params.client,
      chatClient: params.chatClient,
      pdsClient: params.pdsClient,
    },
  )
  context.postUri.contents = result.uris[0]
  if params.topicsEnabled {
    let values = ComposerPublication.publishedTopicValues(context.filteredThread.posts)
    NativeControl.tryCatchSync(
      () => {
        let did = Client.assertDid(params.pdsClient)
        values->Array.reverse
        RecentTopics.rememberPublishedTopics(did, values)
      },
      error =>
        Logger.logger.error(
          LoggerTypes.Text("Failed to save recent post topics"),
          Some(({safeMessage: error}: safeLog)),
        ),
    )
  }
  ComposerPublication.reportPublishedVideos(context.filteredThread.posts)
  switch context.postUri.contents {
  | Some(uri) if JsValue.isTruthy(uri) => await observePublished({context, uri})
  | _ => ()
  }
}

// The real native finally encloses both the network write and optional appview
// observation, and reports metrics after the same success/error callback.
let publishWithMetrics = NativeControl.createPreparedAwaitRecoveryWithOptions(
  context => context,
  _ => None,
  (_, _) => (),
  submitPost,
  (_, _) => true,
  (context, error) => {
    let params = context.params
    params.setError(
      ComposerPublication.publishErrorMessage(error, context.filteredThread.posts, params.i18n),
    )
    params.setIsPublishing(false)
    false
  },
  {
    guardPreparation: false,
    onFinally: context => {
      let params = context.params
      ComposerPublication.reportPublishMetrics(
        params.analytics,
        context.postUri.contents,
        context.filteredThread.posts,
        params.replyTo->Option.map(JsValue.toUnknown),
        params.currentLanguages,
        params.linkQueries,
      )
    },
  },
)

let publish = async (params: publishParams) => {
  if !params.isPublishing && !params.isSavingDraft && params.canPost {
    let {kind, filteredThread} = params.getFilteredThread()
    if (
      ComposerLinkValidation.validatePublishPolls(
        filteredThread.posts,
        params.dispatch,
        params.setPollQuestionErrorKey,
      )
    ) {
      if kind === #"non-trailing" && !params.skipEmptyConfirmedRef.current {
        params.emptyPostsPromptControl->BadgeUi.openDialog
      } else if ComposerPublication.hasPendingVideo(filteredThread.posts) {
        params.setPublishOnUpload(true)
      } else {
        params.skipEmptyConfirmedRef.current = false
        params.setError("")
        params.setIsPublishing(true)
        let context = {params, filteredThread, postUri: ref(None), successData: ref(None)}
        let success = await publishWithMetrics(context)
        if success {
          let replyTo = params.replyTo->Option.map(JsValue.toUnknown)
          let postUri = context.postUri.contents
          ComposerPublication.finishPublishing(
            params.analytics,
            postUri,
            replyTo,
            params.composerState,
            params.loadedDraftCreatedAt,
            params.cleanupPublishedDraft,
            params.languagePrefs,
            params.currentLanguages,
          )
          ComposerCompletion.complete(
            params.client,
            params.initQuote,
            replyTo,
            postUri,
            context.successData.contents,
            params.onPost,
            params.onPostSuccess,
            params.onClose,
            filteredThread.posts,
            params.currentAccount,
            params.navigation,
            params.i18n,
          )
        }
      }
    }
  }
}
