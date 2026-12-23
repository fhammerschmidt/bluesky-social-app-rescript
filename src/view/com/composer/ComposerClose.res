module T = ComposerDraftTypes
module V = Bindings.JsValue
module Keyboard = Bindings.NativeApi.Keyboard
module BackHandler = Bindings.NativeApi.BackHandler

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIPad: bool = "IS_IPAD"

@module("./videos/VideoTranscodeBackdrop")
external clearThumbnailCache: VideoComposerUi.queryClient => unit = "clearThumbnailCache"

@module("./drafts/state/storage") external revokeAllMediaUrls: unit => unit = "revokeAllMediaUrls"

let useDispatchPost = (composerDispatch, activePostId) =>
  React.useCallback1(
    postAction => composerDispatch(T.UpdatePost({postId: activePostId, postAction}))->ignore,
    [activePostId],
  )

let useClearVideo = composerDispatch =>
  React.useCallback1(
    postId => composerDispatch(T.UpdatePost({postId, postAction: EmbedRemoveVideo({})}))->ignore,
    [composerDispatch],
  )

let useClose = (closeComposer, queryClient) => React.useCallback2(() => {
    if isAndroid {
      Keyboard.dismiss()
    }
    closeComposer()
    clearThumbnailCache(queryClient)
    revokeAllMediaUrls()
  }, (closeComposer, queryClient))

type analytics
type discardMetric = {logContext: [#ComposerClose], hadContent: bool, textLength: int}
@send external discardMetric: (analytics, @as("draft:discard") _, discardMetric) => unit = "metric"

let hasEmbedOrPollContent = (post: T.post) =>
  V.isTruthy(post.embed.media) ||
  V.isTruthy(post.embed.link) ||
  switch post.poll {
  | Some(poll) if V.isTruthy(poll) => PollState.hasPollContent(poll)
  | _ => false
  }

let useDiscard = (posts: array<T.post>, ax, onClose) => React.useCallback3(() => {
    let hasContent =
      posts->Array.some(post =>
        post.richtext->Bindings.RichText.text->String.trim->String.length > 0 ||
          hasEmbedOrPollContent(post)
      )
    discardMetric(
      ax,
      {
        logContext: #ComposerClose,
        hadContent: hasContent,
        textLength: (posts->Array.getUnsafe(0)).richtext->Bindings.RichText.text->String.length,
      },
    )
    onClose()->ignore
  }, (posts, ax, onClose))

let useIsComposerEmpty = posts =>
  React.useMemo1(() => ComposerValidation.isComposerEmpty(posts), [posts])

let useClearComposer = (composerDispatch, initInteractionSettings) =>
  React.useCallback2(
    () => composerDispatch(T.Clear({initInteractionSettings: initInteractionSettings}))->ignore,
    (composerDispatch, initInteractionSettings),
  )

type viewStyles = {paddingTop: float, paddingBottom: float}

let useViewStyles = (): viewStyles => {
  let insets = Bindings.NativeSafeArea.useInsets()
  React.useMemo2(() => {
    paddingTop: isAndroid || isIPad ? insets.top : 0.,
    paddingBottom: insets.bottom,
  }, (insets.top, insets.bottom))
}

let useCancel = (
  isSavingDraft,
  textInputRef: React.ref<Nullable.t<ComposerTextInputUi.api>>,
  composerState: T.state,
  closeAllDialogs,
  discardPromptControl,
  onClose,
) => React.useCallback7(() => {
    if !isSavingDraft {
      let popupClosed = switch textInputRef.current {
      | Nullable.Value(input) => input->(value => value.ComposerTextInputUi.maybeClosePopup())
      | _ => false
      }
      if !popupClosed {
        let hasContent =
          composerState.thread.posts->Array.some(post =>
            post.shortenedGraphemeLength > 0 || hasEmbedOrPollContent(post)
          )
        if hasContent && (!V.isTruthy(composerState.draftId) || composerState.isDirty) {
          closeAllDialogs()->ignore
          Keyboard.dismiss()
          discardPromptControl->BadgeUi.openDialog
        } else {
          onClose()->ignore
        }
      }
    }
  }, (
    isSavingDraft,
    composerState.thread,
    composerState.draftId,
    composerState.isDirty,
    closeAllDialogs,
    discardPromptControl,
    onClose,
  ))

let useCancelHandle = (cancelRef, onPressCancel, closeAllDialogs) => {
  Bindings.ReactState.useImperativeHandleEveryRender(cancelRef, () => {
    ComposerLifecycle.onPressCancel: onPressCancel,
  })
  React.useEffect2(() =>
    if isAndroid {
      let backHandler = BackHandler.addHardwareBackListener(() => {
        if !closeAllDialogs() {
          onPressCancel()
        }
        true
      })
      Some(() => backHandler->BackHandler.remove)
    } else {
      None
    }
  , (onPressCancel, closeAllDialogs))
}
