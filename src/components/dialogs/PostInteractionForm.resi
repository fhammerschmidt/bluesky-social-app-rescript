type props = {
  replySettingsDisabled?: bool,
  isSaving?: bool,
  onSave: unit => unit,
  postgate: PostgatePolicy.record,
  onChangePostgate: PostgatePolicy.record => unit,
  threadgateAllowUISettings: array<ThreadgateTypes.setting>,
  onChangeThreadgateAllowUISettings: array<ThreadgateTypes.setting> => unit,
  canSave?: bool,
  hasPoll?: bool,
  isDirty?: bool,
  persist?: bool,
  onChangePersist?: bool => unit,
}

let make: React.component<props>

external saveCallback: (unit => promise<unit>) => unit => unit = "%identity"
