module Profile = Bindings.ProfileModeration
type sort = [#latest | #top]
type sortOptions = {sort: sort}
type followersPage = {followers: array<Profile.view>}
type followsPage = {follows: array<Profile.view>}

@module("#/state/queries/profile-followers")
external useProfileFollowersQuery: (
  option<string>,
  sortOptions,
) => ProfileListUi.result<followersPage> = "useProfileFollowersQuery"

@module("#/state/queries/profile-follows")
external useProfileFollowsQuery: (
  option<string>,
  sortOptions,
) => ProfileListUi.result<followsPage> = "useProfileFollowsQuery"

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/lib/routes/navigation")
external getTabNavigationAction: string => Bindings.ReactNavigation.action =
  "getTabNavigationAction"

let userDid = () => {
  let {?currentAccount} = BadgeUi.useSession()
  currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did)
}

let useSortEnabled = ax => {
  let features = ax->PostUi.features
  // React Compiler memoizes the original feature evaluation by features identity.
  React.useMemo1(() => features->PostUi.enabled(features->PostUi.followSortEnable), [features])
}

let contactsSettingDisabled = features =>
  features->PostUi.enabled(features->PostUi.importContactsSettingsDisable)

let pageLength = data =>
  switch data {
  | Nullable.Value(data) => data.ProfileListUi.pages->Nullable.toOption->Option.map(Array.length)
  | _ => None
  }
