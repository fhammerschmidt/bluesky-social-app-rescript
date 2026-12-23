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
  topBarAnimatedStyle: Bindings.NativeStyle.t,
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

type errorProps = {
  error: string,
  videoState: videoState,
  clearError: unit => unit,
  clearVideo: unit => unit,
}

type toolbarProps = {style: Bindings.NativeStyle.t, children: React.element}
type videoProps = {state: ComposerVideoState.state}
let \"ComposerTopBar": React.component<topBarProps>
let \"AltTextReminder": React.component<altTextProps>
let \"ErrorBanner": React.component<errorProps>
let \"ToolbarWrapper": React.component<toolbarProps>
let \"VideoUploadToolbar": React.component<videoProps>
