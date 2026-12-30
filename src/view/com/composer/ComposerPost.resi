type textRef = React.ref<Nullable.t<ComposerTextInputUi.api>>

type props = {
  post: ComposerDraftTypes.post,
  dispatch: ComposerDraftTypes.action => unit,
  textInputRef: Null.t<textRef>,
  topicsEnabled: bool,
  topicDisabled: bool,
  isActive: bool,
  isReply: bool,
  isFirstPost: bool,
  isLastPost: bool,
  isPartOfThread: bool,
  canRemovePost: bool,
  canRemoveQuote: bool,
  onClearVideo: string => unit,
  onSelectVideo: (string, ExpoImagePicker.asset) => promise<unit>,
  onError: string => unit,
  onPublish: SdkRichText.t => unit,
  pollQuestionErrorKey?: float,
  onPollErrorShown?: NativeView.node => unit,
}

let \"ComposerPost": React.component<props>
