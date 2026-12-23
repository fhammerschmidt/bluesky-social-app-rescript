type inputRef = React.ref<Nullable.t<ComposerTextInputUi.api>>

type props = {
  post: ComposerDraftTypes.post,
  dispatch: ComposerDraftTypes.postAction => unit,
  canAddPoll: bool,
  showAddButton: bool,
  onError: string => unit,
  onSelectVideo: (string, Bindings.ExpoImagePicker.asset) => unknown,
  onAddPost: unit => unit,
  currentLanguages: array<string>,
  onSelectLanguage: string => unit,
  languageNudgeAt: float,
  openGallery?: bool,
  textInputRef: inputRef,
}

let \"ComposerFooter": props => React.element
