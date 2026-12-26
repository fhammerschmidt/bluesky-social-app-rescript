type props = {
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

let make: React.component<props>
