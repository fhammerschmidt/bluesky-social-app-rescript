module Lingui = Bindings.Lingui

let \"ProfileFollowersScreen" = React.component(({route}: ProfileScreenUi.props) => {
  let name = route.params.name
  let {data: resolvedDid} = ProfileScreenUi.useResolveDidQuery(name)
  let {data: profile} = ProfileScreenUi.useProfileQuery({did: resolvedDid})
  <LayoutHeaderUi.Screen testID="profileFollowersScreen">
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        {switch profile {
        | Nullable.Value(profile) =>
          <>
            <LayoutHeaderUi.TitleText>
              {React.string(ProfileScreenUi.displayName(profile))}
            </LayoutHeaderUi.TitleText>
            <LayoutHeaderUi.SubtitleText>
              {Lingui.trans(
                Lingui.msg({
                  message: Lingui.pluralText(
                    ProfileScreenUi.count(profile->Bindings.ProfileModeration.followersCount),
                    {one: "# follower", other: "# followers"},
                  ),
                }),
              )}
            </LayoutHeaderUi.SubtitleText>
          </>
        | Null => React.null
        | Undefined => Bindings.ReactElements.undefined
        }}
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
    <ProfileScreenUi.Followers name />
  </LayoutHeaderUi.Screen>
})
