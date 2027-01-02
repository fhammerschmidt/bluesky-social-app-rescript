import {useCallback, useReducer, useRef, useState} from 'react'
import {useLingui} from '@lingui/react/macro'
import {useNavigation} from '@react-navigation/native'
import {useQueries, useQuery, useQueryClient} from '@tanstack/react-query'

import * as apilib from '#/lib/api/index'
import {type NavigationProp} from '#/lib/routes/types'
import {logger} from '#/logger'
import {useDialogStateControlContext} from '#/state/dialogs'
import {
  useLanguagePrefs,
  useLanguagePrefsApi,
} from '#/state/preferences/LanguagePreferences'
import {useRequireAltTextEnabled} from '#/state/preferences/PreferenceProviders'
import {usePreferencesQuery} from '#/state/queries/preferences'
import {resolveLinkQueryOptions} from '#/state/queries/resolveLink'
import {
  useAppviewClient,
  useChatClient,
  usePdsClient,
  useSession,
} from '#/state/session'
import {useComposerControls} from '#/state/shell/ShellComposerState'
import {
  type ComposerOpts,
  type OnPostSuccessData,
} from '#/state/shell/ShellComposerState'
import * as Prompt from '#/components/Prompt'
import {useAnalytics} from '#/analytics'
import {useHasPollEndPassed} from '#/features/polls/useHasPollEndPassed'
import * as Close from './ComposerClose'
import * as Completion from './ComposerCompletion'
import {ComposerFrame} from './ComposerFrame'
import {useComposerLanguage} from './ComposerLanguage'
import {type CancelRef, useComposerScrollNavigation} from './ComposerLifecycle'
import * as LinkValidation from './ComposerLinkValidation'
import * as Publication from './ComposerPublication'
import * as Session from './ComposerSession'
import * as Validation from './ComposerValidation'
import {useRestoreVideo, useSelectVideo} from './ComposerVideoActions'
import {
  useCleanupPublishedDraftMutation,
  useSaveDraftMutation,
} from './drafts/state/DraftQueries'
import {
  composerReducer,
  createComposerState,
  type PostDraft,
} from './state/composer'
import {NO_VIDEO, type NoVideoState, type VideoState} from './state/video'
import {type TextInputRef} from './text-input/TextInput.types'
import {rememberPublishedTopics} from './topics/recentTopics'

export {type CancelRef, useComposerCancelRef} from './ComposerLifecycle'

type Props = ComposerOpts
export const ComposePost = ({
  replyTo,
  onPost,
  onPostSuccess,
  quote: initQuote,
  quoteUri: initQuoteUri,
  mention: initMention,
  text: initText,
  topic: initTopic,
  imageUris: initImageUris,
  videoUri: initVideoUri,
  openGallery,
  logContext,
  cancelRef,
}: Props & {
  cancelRef?: React.RefObject<CancelRef | null>
}) => {
  const {currentAccount} = useSession()
  const ax = useAnalytics()
  const topicsEnabled = ax.features.enabled(ax.features.TopicsEnable)
  const client = useAppviewClient()
  const chatClient = useChatClient()
  const pdsClient = usePdsClient()
  const queryClient = useQueryClient()
  /*
   * The host the video service-auth token is minted for. This is the same value
   * that seeds the session's PDS routing, so the audience always matches the host
   * the upload actually reaches; a mismatch would 401 the upload.
   */
  const currentDispatchUrl = currentAccount!.pdsUrl ?? currentAccount!.service
  const {closeComposer} = useComposerControls()
  const {t: l, i18n} = useLingui()
  const requireAltTextEnabled = useRequireAltTextEnabled()
  const langPrefs = useLanguagePrefs()
  const setLangPrefs = useLanguagePrefsApi()
  const textInputRef = useRef<TextInputRef>(null)
  const discardPromptControl = Prompt.usePromptControl()
  const emptyPostsPromptControl = Prompt.usePromptControl()
  const skipEmptyConfirmedRef = useRef(false)
  const {mutateAsync: saveDraft, isPending: isSavingDraft} =
    useSaveDraftMutation()
  const {mutate: cleanupPublishedDraft} = useCleanupPublishedDraftMutation()
  const {closeAllDialogs} = useDialogStateControlContext()
  const {data: preferences} = usePreferencesQuery()
  const navigation = useNavigation<NavigationProp>()

  const [isPublishing, setIsPublishing] = useState(false)
  const [publishingStage, setPublishingStage] = useState('')
  const [error, setError] = useState('')
  /**
   * Counts attempts to post a poll without a question. Nonzero shows the
   * error, and each attempt reveals it again.
   */
  const [pollQuestionErrorKey, setPollQuestionErrorKey] = useState(0)

  /**
   * Track when a draft was created so we can measure draft age in metrics.
   * Set when a draft is loaded via handleSelectDraft.
   */
  const [loadedDraftCreatedAt, setLoadedDraftCreatedAt] = useState<
    string | null
  >(null)

  const {
    currentLanguages,
    replyToLanguages,
    setSelectedPostLanguage,
    onSelectLanguage,
    languageNudgeAt,
    onLanguageNudge,
  } = useComposerLanguage(langPrefs.primaryLanguage, replyTo?.langs)

  const [composerState, composerDispatch] = useReducer(
    composerReducer,
    {
      initImageUris,
      initQuoteUri: initQuote?.uri ?? initQuoteUri,
      initText,
      initTopic: topicsEnabled ? initTopic : undefined,
      initMention,
      initInteractionSettings: preferences?.postInteractionSettings,
    },
    createComposerState,
  )

  const thread = composerState.thread

  /*
   * A quote opened by URI (from a deep link) skips the quote button's checks,
   * so run them once the post resolves. When it can't be quoted, drop the
   * quote and keep whatever else came with it.
   */
  const [uncheckedQuoteUri] = useState(() =>
    initQuoteUri && !initQuote ? thread.posts[0].embed.quote?.uri : undefined,
  )
  const {data: uncheckedQuote, error: uncheckedQuoteError} = useQuery({
    ...resolveLinkQueryOptions(
      {appviewClient: client, chatClient},
      uncheckedQuoteUri ?? '',
    ),
    enabled: !!uncheckedQuoteUri,
  })
  LinkValidation.useQuoteValidation(
    uncheckedQuoteUri,
    uncheckedQuote,
    uncheckedQuoteError,
    thread,
    composerDispatch,
  )

  // Clear error when composer content changes, but only if all posts are
  // back within the character limit.
  const allPostsWithinLimit = Validation.allPostsWithinLimit(thread.posts)
  // Drafts don't store polls, so saving one drops the poll
  const hasPoll = Validation.hasPoll(thread.posts)

  const activePost = thread.posts[composerState.activePostIndex]
  const nextPost: PostDraft | undefined =
    thread.posts[composerState.activePostIndex + 1]
  const dispatch = Close.useDispatchPost(composerDispatch, activePost.id)

  const selectVideo = useSelectVideo(
    l,
    i18n,
    pdsClient,
    currentDispatchUrl,
    composerDispatch,
    ax,
  )

  Session.useInitVideo(initVideoUri, activePost.id, selectVideo)
  Session.useComposerOpen(ax, logContext, replyTo, initQuote, initQuoteUri)

  const clearVideo = Close.useClearVideo(composerDispatch)

  const restoreVideo = useRestoreVideo(
    l,
    i18n,
    pdsClient,
    currentDispatchUrl,
    composerDispatch,
    ax,
  )

  const handleSelectDraft = Session.useLoadDraft(
    composerDispatch,
    restoreVideo,
    ax,
    setLoadedDraftCreatedAt,
  )

  const [publishOnUpload, setPublishOnUpload] = useState(false)

  const onClose = Close.useClose(closeComposer, queryClient)

  const getDraftSaveError = LinkValidation.useDraftSaveError()

  const validateDraftTextOrError = Validation.useValidateDraftTextOrError(
    composerState.thread.posts,
    setError,
  )

  const handleSaveDraft = useCallback(async () => {
    setError('')
    if (!validateDraftTextOrError()) {
      return
    }
    const isNewDraft = !composerState.draftId
    try {
      const result = await saveDraft({
        composerState,
        existingDraftId: composerState.draftId,
      })
      composerDispatch({type: 'mark_saved', draftId: result.draftId})

      LinkValidation.reportDraftSaved(
        ax,
        composerState.thread.posts,
        isNewDraft,
      )

      onClose()
    } catch (e) {
      logger.error('Failed to save draft', {error: e})
      setError(getDraftSaveError(e))
    }
  }, [
    saveDraft,
    composerState,
    composerDispatch,
    onClose,
    ax,
    validateDraftTextOrError,
    getDraftSaveError,
  ])

  // Save without closing - for use by DraftsButton
  const saveCurrentDraft = useCallback(async (): Promise<{
    success: boolean
  }> => {
    setError('')
    if (!validateDraftTextOrError()) {
      return {success: false}
    }
    try {
      const result = await saveDraft({
        composerState,
        existingDraftId: composerState.draftId,
      })
      composerDispatch({type: 'mark_saved', draftId: result.draftId})
      return {success: true}
    } catch (e) {
      setError(getDraftSaveError(e))
      return {success: false}
    }
  }, [
    saveDraft,
    composerState,
    composerDispatch,
    validateDraftTextOrError,
    getDraftSaveError,
  ])

  const handleDiscard = Close.useDiscard(thread.posts, ax, onClose)
  const isComposerEmpty = Close.useIsComposerEmpty(thread.posts)
  const handleClearComposer = Close.useClearComposer(
    composerDispatch,
    preferences?.postInteractionSettings,
  )
  const viewStyles = Close.useViewStyles()
  const onPressCancel = Close.useCancel(
    isSavingDraft,
    textInputRef,
    composerState,
    closeAllDialogs,
    discardPromptControl,
    onClose,
  )
  Close.useCancelHandle(cancelRef, onPressCancel, closeAllDialogs)

  const missingAltError = Validation.useMissingAltError(
    thread,
    requireAltTextEnabled,
  )

  // Subscribe to the resolve-link cache for any link URIs in the thread so we
  // can detect chat invites that resolved to no preview (revoked/expired) and
  // block publishing - otherwise the post would go out without the embed.
  const linkUris = Validation.linkUris(thread.posts)
  const linkQueries = useQueries({
    queries: linkUris.map(uri => ({
      ...resolveLinkQueryOptions({appviewClient: client, chatClient}, uri),
      enabled: false,
    })),
  })
  const hasUnavailableChatInvite =
    LinkValidation.hasUnavailableChatInvite(linkQueries)

  // Only a thread's first post can have a poll
  const hasPollEnded = useHasPollEndPassed(thread.posts[0].poll?.end)

  const canPost = Validation.canPost(thread, {
    missingAltError,
    hasUnavailableChatInvite,
    hasPollEnded,
  })

  const getFilteredThread = useCallback(
    () => Validation.getFilteredThread(thread),
    [thread],
  )

  const onPressPublish = useCallback(async () => {
    if (isPublishing || isSavingDraft) {
      return
    }

    if (!canPost) {
      return
    }
    const {type: emptyType, filteredThread} = getFilteredThread()

    if (
      !LinkValidation.validatePublishPolls(
        filteredThread.posts,
        composerDispatch,
        setPollQuestionErrorKey,
      )
    )
      return

    if (emptyType === 'non-trailing' && !skipEmptyConfirmedRef.current) {
      emptyPostsPromptControl.open()
      return
    }

    if (Publication.hasPendingVideo(filteredThread.posts)) {
      setPublishOnUpload(true)
      return
    }

    skipEmptyConfirmedRef.current = false
    setError('')
    setIsPublishing(true)

    let postUri: string | undefined
    let postSuccessData: OnPostSuccessData
    try {
      logger.info(`composer: posting...`)
      postUri = (
        await apilib.post(queryClient, {
          thread: filteredThread,
          includeTopics: topicsEnabled,
          replyTo: replyTo?.uri,
          onStateChange: setPublishingStage,
          langs: currentLanguages,
          appviewClient: client,
          chatClient,
          pdsClient,
        })
      ).uris[0]

      if (topicsEnabled) {
        const values = Publication.publishedTopicValues(filteredThread.posts)
        try {
          rememberPublishedTopics(pdsClient.assertDid, values.reverse())
        } catch (e) {
          logger.error('Failed to save recent post topics', {safeMessage: e})
        }
      }

      Publication.reportPublishedVideos(filteredThread.posts)

      /*
       * Wait for app view to have received the post(s). If this fails, it's
       * ok, because the post _was_ actually published above.
       */
      try {
        if (postUri) {
          logger.info(`composer: waiting for app view`)

          const posts = await Completion.waitForPublishedThread(
            client,
            postUri,
            filteredThread.posts.length,
          )
          postSuccessData = {
            replyToUri: replyTo?.uri,
            posts,
          }
        }
      } catch (waitErr) {
        logger.info(`composer: waiting for app view failed`, {
          safeMessage: waitErr,
        })
      }
    } catch (e) {
      setError(Publication.publishErrorMessage(e, filteredThread.posts, i18n))
      setIsPublishing(false)
      return
    } finally {
      Publication.reportPublishMetrics(
        ax,
        postUri,
        filteredThread.posts,
        replyTo,
        currentLanguages,
        linkQueries,
      )
    }
    Publication.finishPublishing(
      ax,
      postUri,
      replyTo,
      composerState,
      loadedDraftCreatedAt,
      cleanupPublishedDraft,
      setLangPrefs,
      currentLanguages,
    )
    Completion.complete(
      client,
      initQuote,
      replyTo,
      postUri,
      postSuccessData,
      onPost,
      onPostSuccess,
      onClose,
      filteredThread.posts,
      currentAccount,
      navigation,
      i18n,
    )
  }, [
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
    currentAccount?.handle,
    composerState.draftId,
    composerState.originalLocalRefs,
    composerState.isDirty,
    cleanupPublishedDraft,
    loadedDraftCreatedAt,
    emptyPostsPromptControl,
    getFilteredThread,
    linkQueries,
  ])

  const handleConfirmSkipEmpty = Session.confirmSkipEmpty(
    skipEmptyConfirmedRef,
    onPressPublish,
  )
  const onComposerPostPublish = Session.usePostPublish(onPressPublish)
  Session.usePublishOnUpload(
    thread.posts,
    onPressPublish,
    publishOnUpload,
    setPublishOnUpload,
  )

  // TODO: It might make more sense to display this error per-post.
  // Right now we're just displaying the first one.
  const firstError = Validation.firstErroredVideo(thread.posts)
  const erroredVideoPostId = firstError?.postId
  const erroredVideo: VideoState | NoVideoState = firstError?.video ?? NO_VIDEO

  const isLastThreadedPost = thread.posts.length > 1 && nextPost === undefined
  const {scrollViewRef, scrollIntoView, scrollTracker, keyboardVerticalOffset} =
    useComposerScrollNavigation(composerState, textInputRef, isLastThreadedPost)

  return (
    <ComposerFrame
      composerState={composerState}
      activePost={activePost}
      nextPost={nextPost}
      replyTo={replyTo}
      hasInitialQuote={!!initQuote}
      topicsEnabled={topicsEnabled}
      textInputRef={textInputRef}
      openGallery={openGallery}
      replyToLanguages={replyToLanguages}
      currentLanguages={currentLanguages}
      languageNudgeAt={languageNudgeAt}
      onAcceptSuggestedLanguage={setSelectedPostLanguage}
      onLanguageNudge={onLanguageNudge}
      onSelectLanguage={onSelectLanguage}
      dispatch={dispatch}
      composerDispatch={composerDispatch}
      selectVideo={selectVideo}
      clearVideo={clearVideo}
      setError={setError}
      isPublishing={isPublishing}
      isSavingDraft={isSavingDraft}
      publishOnUpload={publishOnUpload}
      publishingStage={publishingStage}
      canPost={canPost}
      isComposerEmpty={isComposerEmpty}
      allPostsWithinLimit={allPostsWithinLimit}
      hasPoll={hasPoll}
      error={error}
      missingAltError={missingAltError}
      erroredVideo={erroredVideo}
      erroredVideoPostId={erroredVideoPostId}
      viewStyles={viewStyles}
      keyboardVerticalOffset={keyboardVerticalOffset}
      scrollViewRef={scrollViewRef}
      scrollTracker={scrollTracker}
      onPressCancel={onPressCancel}
      onPressPublish={onPressPublish}
      handleSelectDraft={handleSelectDraft}
      saveCurrentDraft={saveCurrentDraft}
      handleClearComposer={handleClearComposer}
      onComposerPostPublish={onComposerPostPublish}
      scrollIntoView={scrollIntoView}
      pollQuestionErrorKey={pollQuestionErrorKey}
      discardPromptControl={discardPromptControl}
      emptyPostsPromptControl={emptyPostsPromptControl}
      handleDiscard={handleDiscard}
      handleSaveDraft={handleSaveDraft}
      handleConfirmSkipEmpty={handleConfirmSkipEmpty}
    />
  )
}
