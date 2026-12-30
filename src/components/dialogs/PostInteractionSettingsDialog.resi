type props = PostInteractionController.props

type composerProps = {
  control: BadgeUi.dialogControl,
  canSave?: bool,
  onSave: unit => unit,
  isSaving?: bool,
  postgate: PostgatePolicy.record,
  onChangePostgate: PostgatePolicy.record => unit,
  threadgateAllowUISettings: array<ThreadgateTypes.setting>,
  onChangeThreadgateAllowUISettings: array<ThreadgateTypes.setting> => unit,
  replySettingsDisabled?: bool,
  hasPoll?: bool,
  isDirty?: bool,
  persist?: bool,
  onChangePersist?: bool => unit,
}

let \"PostInteractionSettingsControlledDialog": React.component<composerProps>
let \"PostInteractionSettingsDialog": React.component<props>
let \"PostInteractionSettingsDialogControlledInner": React.component<props>
let \"PostInteractionSettingsForm": React.component<PostInteractionForm.props>
let usePrefetchPostInteractionSettings: PostInteractionPrefetch.props => unit => promise<unit>

let make: React.component<props>
