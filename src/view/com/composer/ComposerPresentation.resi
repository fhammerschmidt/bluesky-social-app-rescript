type topBarProps = {
  isPublishing: bool,
  isSavingDraft: bool,
  publishingStage: string,
  canPost: bool,
  isReply: bool,
  isPublishQueued: bool,
  isThread: bool,
  onCancel: unit => unit,
  onPublish: unit => unit,
  onSelectDraft: DraftTypes.summary => unit,
  onSaveDraft: unit => promise<DraftsButton.saveResult>,
  onDiscard: unit => unit,
  isEmpty: bool,
  isDirty: bool,
  isEditingDraft: bool,
  canSaveDraft: bool,
  hasPoll: bool,
  textLength: float,
  topBarAnimatedStyle: NativeStyle.t,
  children?: React.element,
}

type altTextProps = {error: string}
type videoView = {mimeType: string}

type videoState = {
  status: string,
  progress: float,
  error?: string,
  jobId?: string,
  video: Nullable.t<videoView>,
}

external fromVideo: ComposerVideoState.state => videoState = "%identity"
external fromIdle: ComposerVideoState.idleState => videoState = "%identity"

type errorProps = {
  error: string,
  videoState: videoState,
  clearError: unit => unit,
  clearVideo: unit => unit,
}

type toolbarProps = {style: NativeStyle.t, children: React.element}
type videoProps = {state: ComposerVideoState.state}
let \"ComposerTopBar": React.component<topBarProps>
let \"AltTextReminder": React.component<altTextProps>
let \"ErrorBanner": React.component<errorProps>
let \"ToolbarWrapper": React.component<toolbarProps>
let \"VideoUploadToolbar": React.component<videoProps>

module Button: {
  type props = {
    label: string,
    variant?: [#ghost],
    color: [#primary | #secondary],
    shape?: [#default | #round],
    size: [#tiny | #small],
    style?: NativeStyle.t,
    hoverStyle?: NativeStyle.t,
    onPress: unit => unit,
    disabled?: bool,
    accessibilityHint?: string,
    testID?: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText: {
  type props = {style: NativeStyle.t, maxFontSizeMultiplier: float, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}
