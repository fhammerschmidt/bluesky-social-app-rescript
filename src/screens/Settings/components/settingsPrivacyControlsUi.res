type profileRecord
@get external recordLabels: profileRecord => unknown = "labels"
@set external setRecordLabels: (profileRecord, LexiconBindings.selfLabels) => unit = "labels"

type profileUpdate = {
  profile: ProfileModeration.view,
  updates: profileRecord => profileRecord,
  checkCommitted: Nullable.t<ProfileModeration.view> => bool,
}

type profileMutation = {mutate: profileUpdate => unit, isPending: bool}

@module("#/state/queries/profile")
external useProfileUpdateMutation: unit => profileMutation = "useProfileUpdateMutation"

module DisableEmail2FADialog = {
  @module("#/screens/Settings/components/DisableEmail2FADialog")
  external make: React.component<SettingsAccountUi.controlProps> = "DisableEmail2FADialog"
}
