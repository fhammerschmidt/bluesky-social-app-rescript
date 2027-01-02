type inputRef = React.ref<Nullable.t<ComposerTextInputUi.api>>

type props = {
  post: ComposerDraftTypes.post,
  dispatch: ComposerDraftTypes.postAction => unit,
  canAddPoll: bool,
  showAddButton: bool,
  onError: string => unit,
  onSelectVideo: (string, ExpoImagePicker.asset) => promise<unit>,
  onAddPost: unit => unit,
  currentLanguages: array<string>,
  onSelectLanguage: string => unit,
  languageNudgeAt: float,
  openGallery?: bool,
  textInputRef: inputRef,
}

let \"ComposerFooter": props => React.element

module Camera: {
  type props = {disabled: bool, onAdd: array<ComposerDraftTypes.image> => unit}

  @module("#/view/com/composer/photos/OpenCameraBtn")
  external make: React.component<props> = "OpenCameraBtn"
}
