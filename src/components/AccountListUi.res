type profilesResult = {profiles: array<ProfileModeration.view>}
type options = {handles: array<string>}

@module("#/state/queries/profile")
external useProfilesQuery: options => ReactQuery.fullQueryResult<profilesResult> =
  "useProfilesQuery"

@module("#/lib/jwt") external isJwtExpired: string => bool = "isJwtExpired"

module RenderButton = {
  type props = {
    testID: string,
    style: NativeStyle.t,
    onPress?: unit => unit,
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
