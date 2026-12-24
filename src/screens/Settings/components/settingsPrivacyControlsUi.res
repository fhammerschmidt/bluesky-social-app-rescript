type visibility = {hideFromAlgorithmicRecommendations: Nullable.t<bool>}
type visibilityQuery = {data: Nullable.t<visibility>, isPending: bool}
type visibilityMutation = {mutate: bool => unit, isPending: bool}

@module("#/state/queries/content-visibility")
external useContentVisibilityQuery: unit => visibilityQuery = "useContentVisibilityQuery"

@module("#/state/queries/content-visibility")
external useContentVisibilityMutation: unit => visibilityMutation = "useContentVisibilityMutation"

type profileRecord
@get external recordLabels: profileRecord => unknown = "labels"
@set external setRecordLabels: (profileRecord, LexiconBindings.selfLabels) => unit = "labels"

type profileUpdate = {
  profile: Bindings.ProfileModeration.view,
  updates: profileRecord => profileRecord,
  checkCommitted: Nullable.t<Bindings.ProfileModeration.view> => bool,
}

type profileMutation = {mutate: profileUpdate => unit, isPending: bool}

@module("#/state/queries/profile")
external useProfileUpdateMutation: unit => profileMutation = "useProfileUpdateMutation"

@module("#/components/dialogs/EmailDialog") @scope("EmailDialogScreenID")
external manage2FA: SettingsAccountUi.emailScreenId = "Manage2FA"

module DisableEmail2FADialog = {
  @module("#/screens/Settings/components/DisableEmail2FADialog")
  external make: React.component<SettingsAccountUi.controlProps> = "DisableEmail2FADialog"
}
