type props = {
  ...ShellComposerState.options,
  cancelRef?: React.ref<Null.t<ComposerLifecycle.cancelRef>>,
}

@react.componentWithProps
let make = (
  {
    ?replyTo,
    ?onPost,
    ?onPostSuccess,
    quote: ?initQuote,
    quoteUri: ?initQuoteUri,
    mention: ?initMention,
    text: ?initText,
    topic: ?initTopic,
    imageUris: ?initImageUris,
    videoUri: ?initVideoUri,
    ?openGallery,
    ?logContext,
    ?cancelRef,
  }: props,
) => {
  let {currentAccount} = SessionContexts.useSession()
  let ax = Analytics.useAnalytics()
  let topicsEnabled = ax.features.enabled(Analytics.topicsEnable(ax.features))
  let client = SessionContexts.useAppviewClient()
  let chatClient = SessionContexts.useChatClient()
  let pdsClient = SessionContexts.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  // The token audience must match the session's actual upload PDS.
  let currentDispatchUrl = switch currentAccount {
  | Some(account) => account.pdsUrl->Option.getOr(account.service)
  | None => JsError.throwWithMessage("Composer requires an authenticated account")
  }
  let {closeComposer} = ShellComposerState.useComposerControls()
  let {translate: l, i18n} = Lingui.useLingui()
  let requireAltTextEnabled = AltTextRequired.useRequireAltTextEnabled()
  let langPrefs = LanguagePreferences.useLanguagePrefs()
  let setLangPrefs = LanguagePreferences.useLanguagePrefsApi()
  let textInputRef = React.useRef(Nullable.null)
  let discardPromptControl = Prompt.usePromptControl()
  let emptyPostsPromptControl = Prompt.usePromptControl()
  let skipEmptyConfirmedRef = React.useRef(false)
  let {mutateAsync: saveDraft, isPending: isSavingDraft} = DraftQueries.useSaveDraftMutation()
  let {mutate: cleanupPublishedDraft} = DraftQueries.useCleanupPublishedDraftMutation()
  let {?closeAllDialogs} = DialogStateContext.useDialogStateControlContext()
  let closeAllDialogs = closeAllDialogs->Option.getUnsafe
  let preferences = PreferenceQueries.usePreferencesQuery()->ReactQuery.fullData
  let interactionSettings =
    preferences->Option.map(p => p.postInteractionSettings)->Nullable.fromOption
  let navigation = ReactNavigation.useNavigation()

  let (isPublishing, setIsPublishing) = ReactState.useBoolState(false)
  let (publishingStage, setPublishingStage) = ReactState.useStringState("")
  let (error, setError) = ReactState.useStringState("")
  // Each attempt to publish a poll without a question reveals the error.
  let (pollQuestionErrorKey, setPollQuestionErrorKey) = ReactState.useFloatUpdaterState(0.)
  let (loadedDraftCreatedAt, setLoadedDraftCreatedAt) = ReactState.useNullStringState(Null.null)
  let {
    currentLanguages,
    replyToLanguages,
    setSelectedPostLanguage,
    onSelectLanguage,
    languageNudgeAt,
    onLanguageNudge,
  } = ComposerLanguage.useComposerLanguage(
    langPrefs.primaryLanguage,
    replyTo->Option.flatMap(p => p.langs),
  )

  let (composerState, composerDispatch) = React.useReducerWithMapState(
    Composer.composerReducer,
    (
      {
        initImageUris: Nullable.fromOption(initImageUris),
        initQuoteUri: switch initQuote {
        | Some(quote) => Nullable.make(RescriptAtproto.PostView.uri(quote))
        | None => Nullable.fromOption(initQuoteUri)
        },
        initText: Nullable.fromOption(initText),
        initTopic: ?(topicsEnabled ? initTopic : None),
        initMention: Nullable.fromOption(initMention),
        initInteractionSettings: interactionSettings,
      }: ComposerDraftTypes.initialOptions
    ),
    Composer.createComposerState,
  )
  let thread = composerState.thread

  // Check URI-only quotes once resolution completes, without discarding other initial content.
  let (uncheckedQuoteUri, _) = React.useState(() =>
    if JsValue.isTruthy(initQuoteUri) && !JsValue.isTruthy(initQuote) {
      switch (thread.posts->Array.getUnsafe(0)).embed.quote {
      | Nullable.Value(quote) => Some(quote.uri)
      | _ => None
      }
    } else {
      None
    }
  )
  let clients: ResolveLink.clients = {appviewClient: client, chatClient}
  let uncheckedQuote = ReactQuery.useEnabledStaleQuery(
    ResolveLink.enabledLinkQueryOptions(
      clients,
      uncheckedQuoteUri->Option.getOr(""),
      JsValue.isTruthy(uncheckedQuoteUri),
    ),
  )
  ComposerLinkValidation.useQuoteValidation(
    uncheckedQuoteUri,
    uncheckedQuote.data,
    ReactQuery.observedReason(uncheckedQuote),
    thread,
    composerDispatch,
  )

  let allPostsWithinLimit = ComposerValidation.allPostsWithinLimit(thread.posts)
  let hasPoll = ComposerValidation.hasPoll(thread.posts)
  let activePost = thread.posts->Array.getUnsafe(composerState.activePostIndex)
  let nextPost = thread.posts->Array.get(composerState.activePostIndex + 1)
  let dispatch = ComposerClose.useDispatchPost(composerDispatch, activePost.id)
  let selectVideo = ComposerVideoActions.useSelectVideo(
    l,
    i18n,
    pdsClient,
    currentDispatchUrl,
    composerDispatch,
    ax :> Analytics.baseContext,
  )
  ComposerSession.useInitVideo(Nullable.fromOption(initVideoUri), activePost.id, selectVideo)
  ComposerSession.useComposerOpen(
    ax :> Analytics.baseContext,
    Nullable.fromOption(logContext),
    replyTo,
    initQuote,
    initQuoteUri,
  )
  let clearVideo = ComposerClose.useClearVideo(composerDispatch)
  let restoreVideo = ComposerVideoActions.useRestoreVideo(
    l,
    i18n,
    pdsClient,
    currentDispatchUrl,
    composerDispatch,
    ax :> Analytics.baseContext,
  )
  let handleSelectDraft = ComposerSession.useLoadDraft(
    composerDispatch,
    restoreVideo,
    ax :> Analytics.baseContext,
    setLoadedDraftCreatedAt,
  )
  let (publishOnUpload, setPublishOnUpload) = ReactState.useBoolState(false)
  let onClose = ComposerClose.useClose(closeComposer, queryClient)
  let getDraftSaveError = ComposerLinkValidation.useDraftSaveError()
  let validateDraftTextOrError = ComposerValidation.useValidateDraftTextOrError(
    thread.posts,
    setError,
  )

  let handleSaveDraft = React.useCallback7(() =>
    ComposerPublishActions.saveAndClose({
      composerState,
      saveDraft,
      dispatch: composerDispatch,
      setError,
      validateDraftTextOrError,
      getDraftSaveError,
      analytics: (ax :> Analytics.baseContext),
      onClose,
    })
  , (
    saveDraft,
    composerState,
    composerDispatch,
    onClose,
    ax,
    validateDraftTextOrError,
    getDraftSaveError,
  ))
  let saveCurrentDraft = React.useCallback5(() =>
    ComposerPublishActions.saveCurrentDraft({
      composerState,
      saveDraft,
      dispatch: composerDispatch,
      setError,
      validateDraftTextOrError,
      getDraftSaveError,
    })
  , (saveDraft, composerState, composerDispatch, validateDraftTextOrError, getDraftSaveError))
  let handleDiscard = ComposerClose.useDiscard(thread.posts, ax :> Analytics.baseContext, onClose)
  let isComposerEmpty = ComposerClose.useIsComposerEmpty(thread.posts)
  let handleClearComposer = ComposerClose.useClearComposer(composerDispatch, interactionSettings)
  let viewStyles = ComposerClose.useViewStyles()
  let onPressCancel = ComposerClose.useCancel(
    isSavingDraft,
    textInputRef,
    composerState,
    closeAllDialogs,
    discardPromptControl,
    onClose,
  )
  ComposerClose.useCancelHandle(cancelRef, onPressCancel, closeAllDialogs)

  let missingAltError = ComposerValidation.useMissingAltError(thread, requireAltTextEnabled)
  // Revoked/expired chat invites must not silently publish without their embed.
  let linkUris = ComposerValidation.linkUris(thread.posts)
  let linkQueries = ReactQuery.useQueries({
    queries: linkUris->Array.map(uri => ResolveLink.enabledLinkQueryOptions(clients, uri, false)),
  })
  let hasUnavailableChatInvite = ComposerLinkValidation.hasUnavailableChatInvite(linkQueries)
  let hasPollEnded = UseHasPollEndPassed.useHasPollEndPassed(
    (thread.posts->Array.getUnsafe(0)).poll->Option.map(poll => poll.end)->Nullable.fromOption,
  )
  let canPost = ComposerValidation.canPost(
    thread,
    {missingAltError, hasUnavailableChatInvite, hasPollEnded},
  )
  let getFilteredThread = React.useCallback1(
    () => ComposerValidation.getFilteredThread(thread),
    [thread],
  )

  let onPressPublish = ReactState.useCallback27(() =>
    ComposerPublishActions.publish({
      analytics: (ax :> Analytics.baseContext),
      client,
      chatClient,
      pdsClient,
      queryClient,
      topicsEnabled,
      canPost,
      isPublishing,
      isSavingDraft,
      currentLanguages,
      onClose,
      onPost: Nullable.fromOption(onPost),
      onPostSuccess: Nullable.fromOption(onPostSuccess),
      initQuote: Nullable.fromOption(initQuote),
      replyTo,
      languagePrefs: setLangPrefs,
      navigation,
      currentAccount: Nullable.fromOption(currentAccount),
      composerState,
      cleanupPublishedDraft,
      loadedDraftCreatedAt: switch loadedDraftCreatedAt {
      | Null.Value(value) => Nullable.make(value)
      | Null.Null => Nullable.null
      },
      emptyPostsPromptControl,
      getFilteredThread,
      linkQueries,
      dispatch: composerDispatch,
      setPollQuestionErrorKey,
      skipEmptyConfirmedRef,
      setPublishOnUpload,
      setError,
      setIsPublishing,
      setPublishingStage,
      i18n,
    })
  , (
    l,
    ax,
    client,
    chatClient,
    pdsClient,
    topicsEnabled,
    canPost,
    isPublishing,
    isSavingDraft,
    currentLanguages,
    onClose,
    onPost,
    onPostSuccess,
    initQuote,
    replyTo,
    setLangPrefs,
    queryClient,
    navigation,
    currentAccount->Option.map(account => account.handle),
    composerState.draftId,
    composerState.originalLocalRefs,
    composerState.isDirty,
    cleanupPublishedDraft,
    loadedDraftCreatedAt,
    emptyPostsPromptControl,
    getFilteredThread,
    linkQueries,
  ))
  let handleConfirmSkipEmpty = ComposerSession.confirmSkipEmpty(
    skipEmptyConfirmedRef,
    onPressPublish,
  )
  let onComposerPostPublish = ComposerSession.usePostPublish(onPressPublish)
  ComposerSession.usePublishOnUpload(
    thread.posts,
    onPressPublish,
    publishOnUpload,
    setPublishOnUpload,
  )

  // Display the first video error across the thread.
  let firstError = ComposerValidation.firstErroredVideo(thread.posts)
  let erroredVideoPostId = firstError->Option.map(error => error.postId)
  let erroredVideo = switch firstError {
  | Some(error) => ComposerPresentation.fromVideo(error.video)
  | None => ComposerPresentation.fromIdle(ComposerVideoState.\"NO_VIDEO")
  }
  let isLastThreadedPost = thread.posts->Array.length > 1 && nextPost == None
  let {
    scrollViewRef,
    scrollIntoView,
    scrollTracker,
    keyboardVerticalOffset,
  } = ComposerLifecycle.useComposerScrollNavigation(composerState, textInputRef, isLastThreadedPost)

  <ComposerFrame
    composerState
    activePost
    nextPost
    replyTo
    hasInitialQuote={JsValue.isTruthy(initQuote)}
    topicsEnabled
    textInputRef
    ?openGallery
    replyToLanguages
    currentLanguages
    languageNudgeAt
    onAcceptSuggestedLanguage=setSelectedPostLanguage
    onLanguageNudge
    onSelectLanguage
    dispatch
    composerDispatch
    selectVideo
    clearVideo
    setError
    isPublishing
    isSavingDraft
    publishOnUpload
    publishingStage
    canPost
    isComposerEmpty
    allPostsWithinLimit
    hasPoll
    error
    missingAltError
    erroredVideo
    erroredVideoPostId
    viewStyles
    keyboardVerticalOffset
    scrollViewRef
    scrollTracker
    onPressCancel
    onPressPublish
    handleSelectDraft
    saveCurrentDraft
    handleClearComposer
    onComposerPostPublish
    scrollIntoView
    pollQuestionErrorKey
    discardPromptControl
    emptyPostsPromptControl
    handleDiscard
    handleSaveDraft
    handleConfirmSkipEmpty
  />
}

let \"ComposePost" = make
