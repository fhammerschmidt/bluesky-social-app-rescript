type props = {
  composerState: ComposerDraftTypes.state,
  activePost: ComposerDraftTypes.post,
  nextPost: option<ComposerDraftTypes.post>,
  replyTo: option<ComposerReplyToUi.replyTo>,
  hasInitialQuote: bool,
  topicsEnabled: bool,
  textInputRef: React.ref<Nullable.t<ComposerTextInputUi.api>>,
  openGallery?: bool,
  replyToLanguages: array<string>,
  currentLanguages: array<string>,
  languageNudgeAt: float,
  onAcceptSuggestedLanguage: Null.t<string> => unit,
  onLanguageNudge: unit => unit,
  onSelectLanguage: string => unit,
  dispatch: ComposerDraftTypes.postAction => unit,
  composerDispatch: ComposerDraftTypes.action => unit,
  selectVideo: (string, ExpoImagePicker.asset) => unknown,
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
  viewStyles: NativeStyle.t,
  keyboardVerticalOffset: float,
  scrollViewRef: React.ref<Nullable.t<Reanimated.scrollView>>,
  scrollTracker: ComposerLifecycle.scrollTracker,
  onPressCancel: unit => unit,
  onPressPublish: unit => unknown,
  handleSelectDraft: DraftTypes.summary => unknown,
  saveCurrentDraft: unit => promise<DraftsButton.saveResult>,
  handleClearComposer: unit => unit,
  onComposerPostPublish: SdkRichText.t => unit,
  scrollIntoView: NativeView.node => unit,
  pollQuestionErrorKey: float,
  discardPromptControl: BadgeUi.dialogControl,
  emptyPostsPromptControl: BadgeUi.dialogControl,
  handleDiscard: unit => unit,
  handleSaveDraft: unit => unknown,
  handleConfirmSkipEmpty: unit => unit,
}

let \"ComposerFrame": React.component<props>

module Portal: {
  type props = {children: React.element}

  @module("@bsky.app/bottom-sheet")
  external make: React.component<props> = "BottomSheetPortalProvider"
}
