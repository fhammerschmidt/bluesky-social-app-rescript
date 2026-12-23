module T = ComposerDraftTypes
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Input = ComposerTextInputUi
module Animated = Bindings.Reanimated
module Prompt = DraftUi.Prompt
module Picker = Bindings.ExpoImagePicker

type props = {
  composerState: T.state,
  activePost: T.post,
  nextPost: option<T.post>,
  replyTo: option<ComposerReplyToUi.replyTo>,
  hasInitialQuote: bool,
  topicsEnabled: bool,
  textInputRef: React.ref<Nullable.t<Input.api>>,
  openGallery?: bool,
  replyToLanguages: array<string>,
  currentLanguages: array<string>,
  languageNudgeAt: float,
  onAcceptSuggestedLanguage: Null.t<string> => unit,
  onLanguageNudge: unit => unit,
  onSelectLanguage: string => unit,
  dispatch: T.postAction => unit,
  composerDispatch: T.action => unit,
  selectVideo: (string, Picker.asset) => unknown,
  clearVideo: string => unit,
  setError: string => unit,
  isPublishing: bool,
  isSavingDraft: bool,
  publishOnUpload: bool,
  publishingStage: string,
  canPost: bool,
  isComposerEmpty: bool,
  allPostsWithinLimit: bool,
  hasPoll: bool,
  error: string,
  missingAltError: option<string>,
  erroredVideo: ComposerPresentation.videoState,
  erroredVideoPostId: option<string>,
  viewStyles: Style.t,
  keyboardVerticalOffset: float,
  scrollViewRef: React.ref<Nullable.t<Animated.scrollView>>,
  scrollTracker: ComposerLifecycle.scrollTracker,
  onPressCancel: unit => unit,
  onPressPublish: unit => unknown,
  handleSelectDraft: DraftTypes.summary => unknown,
  saveCurrentDraft: unit => promise<DraftsButton.saveResult>,
  handleClearComposer: unit => unit,
  onComposerPostPublish: Bindings.RichText.t => unit,
  scrollIntoView: View.node => unit,
  pollQuestionErrorKey: float,
  discardPromptControl: BadgeUi.dialogControl,
  emptyPostsPromptControl: BadgeUi.dialogControl,
  handleDiscard: unit => unit,
  handleSaveDraft: unit => unknown,
  handleConfirmSkipEmpty: unit => unit,
}

type atoms = {flex_1: Style.t, flex_grow: Style.t}
@module("#/alf") external atoms: atoms = "atoms"
@module("#/alf") external web: Style.t => Style.t = "web"
@get external contrast200: RescriptUi.palette => string = "contrast_200"
@get @return(nullable) external currentDraftId: T.state => option<string> = "draftId"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isIOS: bool = "IS_IOS"
@module("#/env") external isIPad: bool = "IS_IPAD"

let styles = values => Style.Array(values)

let localStyles = Bindings.NativeApi.StyleSheet.create({
  "stickyFooterWeb": web(
    Style.Object(dict{"position": V.toUnknown("sticky"), "bottom": V.toUnknown(0.)}),
  ),
})

module Portal = {
  type props = {children: React.element}

  @module("@bsky.app/bottom-sheet")
  external make: React.component<props> = "BottomSheetPortalProvider"
}

module SuggestedLanguage = {
  type props = {
    text: string,
    replyToLanguages: array<string>,
    currentLanguages: array<string>,
    onAcceptSuggestedLanguage: Null.t<string> => unit,
    onNudge: unit => unit,
  }

  @module("./select-language/SuggestedLanguage")
  external make: React.component<props> = "SuggestedLanguage"
}

module Pills = {
  let make = ComposerAttachments.\"ComposerPills"
}

module Footer = {
  let make = React.component(ComposerFooter.\"ComposerFooter")
}

module TopBar = {
  let make = ComposerPresentation.\"ComposerTopBar"
}

module AltTextReminder = {
  let make = ComposerPresentation.\"AltTextReminder"
}

module ErrorBanner = {
  let make = ComposerPresentation.\"ErrorBanner"
}

module ReplyTo = {
  let make = React.component(ComposerReplyTo.\"ComposerReplyTo")
}

module Post = {
  let make = ComposerPost.\"ComposerPost"
}

let \"ComposerFrame" = (
  {
    composerState,
    activePost,
    nextPost,
    replyTo,
    hasInitialQuote,
    topicsEnabled,
    textInputRef,
    ?openGallery,
    replyToLanguages,
    currentLanguages,
    languageNudgeAt,
    onAcceptSuggestedLanguage,
    onLanguageNudge,
    onSelectLanguage,
    dispatch,
    composerDispatch,
    selectVideo,
    clearVideo,
    setError,
    isPublishing,
    isSavingDraft,
    publishOnUpload,
    publishingStage,
    canPost,
    isComposerEmpty,
    allPostsWithinLimit,
    hasPoll,
    error,
    missingAltError,
    erroredVideo,
    erroredVideoPostId,
    viewStyles,
    keyboardVerticalOffset,
    scrollViewRef,
    scrollTracker,
    onPressCancel,
    onPressPublish,
    handleSelectDraft,
    saveCurrentDraft,
    handleClearComposer,
    onComposerPostPublish,
    scrollIntoView,
    pollQuestionErrorKey,
    discardPromptControl,
    emptyPostsPromptControl,
    handleDiscard,
    handleSaveDraft,
    handleConfirmSkipEmpty,
  }: props,
) => {
  let a = atoms
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let thread = composerState.thread
  let isReply = V.isTruthy(replyTo)
  let isThread = thread.posts->Array.length > 1
  let isWebFooterSticky = !isNative && isThread
  let footer =
    <>
      <SuggestedLanguage
        text={activePost.richtext->Bindings.RichText.text}
        replyToLanguages
        currentLanguages
        onAcceptSuggestedLanguage
        onNudge=onLanguageNudge
      />
      <Pills
        isReply
        post=activePost
        thread
        dispatch=composerDispatch
        bottomBarAnimatedStyle=scrollTracker.bottomBarAnimatedStyle
      />
      <Footer
        post=activePost
        dispatch
        canAddPoll={!isReply && composerState.activePostIndex == 0}
        showAddButton={!ComposerLifecycle.isEmptyPost(activePost) &&
        switch nextPost {
        | Some(post) if V.isTruthy(post) => !ComposerLifecycle.isEmptyPost(post)
        | _ => true
        }}
        onError=setError
        onSelectVideo=selectVideo
        onAddPost={() => composerDispatch(T.AddPost({}))}
        currentLanguages
        onSelectLanguage
        languageNudgeAt
        openGallery=?openGallery
        textInputRef
      />
    </>
  <Portal>
    <Bindings.NativeKeyboardController.AvoidingView
      testID="composePostView"
      behavior={isIOS ? #padding : #height}
      keyboardVerticalOffset
      automaticOffset=isIPad
      style=a.flex_1
    >
      <View.ModalContainer
        style={styles([a.flex_1, viewStyles])} ariaModal=true accessibilityViewIsModal=true
      >
        <TopBar
          canPost
          isReply
          isPublishQueued=publishOnUpload
          isPublishing
          isSavingDraft
          isThread
          publishingStage
          topBarAnimatedStyle=scrollTracker.topBarAnimatedStyle
          onCancel=onPressCancel
          onPublish={() => onPressPublish()->ignore}
          onSelectDraft={draft => handleSelectDraft(draft)->ignore}
          onSaveDraft=saveCurrentDraft
          onDiscard=handleClearComposer
          isEmpty=isComposerEmpty
          isDirty=composerState.isDirty
          isEditingDraft={V.isTruthy(composerState.draftId)}
          canSaveDraft=allPostsWithinLimit
          hasPoll
          textLength={(thread.posts->Array.getUnsafe(0)).richtext
          ->Bindings.RichText.text
          ->String.length
          ->Int.toFloat}
        >
          {switch missingAltError {
          | Some(error) if V.isTruthy(error) => <AltTextReminder error />
          | _ => React.null
          }}
          <ErrorBanner
            error
            videoState=erroredVideo
            clearError={() => setError("")}
            clearVideo={switch erroredVideoPostId {
            | Some(id) if V.isTruthy(id) => () => clearVideo(id)
            | _ => () => ()
            }}
          />
        </TopBar>
        <Animated.ScrollView
          ref=scrollViewRef
          onScroll=scrollTracker.scrollHandler
          contentContainerStyle=a.flex_grow
          style={styles([
            a.flex_1,
            web(
              Style.Object(
                dict{
                  "scrollbarGutter": V.toUnknown("stable"),
                  "scrollbarColor": V.toUnknown(`${t.palette->contrast200} transparent`),
                  "overscrollBehaviorX": V.toUnknown("contain"),
                },
              ),
            ),
          ])}
          keyboardShouldPersistTaps=#always
          onContentSizeChange=scrollTracker.onScrollViewContentSizeChange
          onLayout=scrollTracker.onScrollViewLayout
        >
          {switch replyTo {
          | Some(replyTo) if V.isTruthy(replyTo) => <ReplyTo replyTo />
          | _ => React.null
          }}
          {React.array(
            thread.posts->Array.mapWithIndex((post, index) => {
              let isActive = post.id == activePost.id
              let content =
                <Post
                  post
                  dispatch=composerDispatch
                  textInputRef={isActive ? Null.make(textInputRef) : Null.null}
                  topicsEnabled
                  topicDisabled={isPublishing || publishOnUpload || isSavingDraft}
                  isFirstPost={index == 0}
                  isLastPost={index == thread.posts->Array.length - 1}
                  isPartOfThread=isThread
                  isReply={index > 0 || isReply}
                  isActive
                  canRemovePost=isThread
                  canRemoveQuote={index > 0 || !hasInitialQuote}
                  onSelectVideo=selectVideo
                  onClearVideo=clearVideo
                  onPublish=onComposerPostPublish
                  onError=setError
                  pollQuestionErrorKey={index == 0 ? pollQuestionErrorKey : 0.}
                  onPollErrorShown=scrollIntoView
                />
              React.jsxsKeyed(
                React.jsxFragment,
                {
                  children: React.array([
                    content,
                    isWebFooterSticky && isActive
                      ? <View style={localStyles["stickyFooterWeb"]}>{footer}</View>
                      : React.null,
                  ]),
                },
                ~key=post.id ++ composerState->currentDraftId->Option.getOr(""),
                (),
              )
            }),
          )}
        </Animated.ScrollView>
        {!isWebFooterSticky ? footer : React.null}
      </View.ModalContainer>
      {if isReply {
        <Prompt.Basic
          control=discardPromptControl
          title={l(Lingui.msg({message: "Discard draft?"}))}
          description=""
          confirmButtonCta={l(Lingui.msg({message: "Discard"}))}
          confirmButtonColor=#negative
          onConfirm=handleDiscard
        />
      } else {
        <Prompt.Outer control=discardPromptControl>
          <Prompt.Content>
            <Prompt.Title>
              {if allPostsWithinLimit {
                V.isTruthy(composerState.draftId)
                  ? Lingui.trans(Lingui.msg({message: "Save changes?"}))
                  : Lingui.trans(Lingui.msg({message: "Save draft?"}))
              } else {
                Lingui.trans(Lingui.msg({message: "Discard post?"}))
              }}
            </Prompt.Title>
            <Prompt.Description>
              {if allPostsWithinLimit {
                V.isTruthy(composerState.draftId)
                  ? Lingui.trans(
                      Lingui.msg({
                        message: "You have unsaved changes to this draft, would you like to save them?",
                      }),
                    )
                  : Lingui.trans(
                      Lingui.msg({
                        message: "Would you like to save this as a draft to edit later?",
                      }),
                    )
              } else {
                Lingui.trans(
                  Lingui.msg({message: "You can only save drafts up to 1000 characters."}),
                )
              }}
              {if allPostsWithinLimit && hasPoll {
                <>
                  {React.string(" ")}
                  {Lingui.trans(Lingui.msg({message: "Polls aren’t saved in drafts."}))}
                </>
              } else {
                React.null
              }}
            </Prompt.Description>
          </Prompt.Content>
          <Prompt.Actions>
            {if allPostsWithinLimit {
              <Prompt.Action
                cta={V.isTruthy(composerState.draftId)
                  ? l(Lingui.msg({message: "Save changes"}))
                  : l(Lingui.msg({message: "Save draft"}))}
                onPress={() => handleSaveDraft()->ignore}
                color=#primary
              />
            } else {
              React.null
            }}
            <Prompt.Cancel cta={l(Lingui.msg({message: "Keep editing"}))} />
            <Prompt.Action
              cta={l(Lingui.msg({message: "Discard"}))} onPress=handleDiscard color=#negative_subtle
            />
          </Prompt.Actions>
        </Prompt.Outer>
      }}
      <Prompt.Basic
        control=emptyPostsPromptControl
        title={l(Lingui.msg({message: "Skip empty posts?"}))}
        description={l(
          Lingui.msg({
            message: "Your thread has empty posts that will be skipped. The remaining posts will be published as a thread.",
          }),
        )}
        confirmButtonCta={l(Lingui.msg({message: "Post anyway"}))}
        cancelButtonCta={l(Lingui.msg({message: "Keep editing"}))}
        onConfirm=handleConfirmSkipEmpty
      />
    </Bindings.NativeKeyboardController.AvoidingView>
  </Portal>
}

let \"ComposerFrame" = React.component(\"ComposerFrame")
