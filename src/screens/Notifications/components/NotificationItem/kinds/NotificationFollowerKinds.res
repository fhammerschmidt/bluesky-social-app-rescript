module Style = NativeStyle
module Types = GroupedNotificationTypes

let isFollowerNotification = notification =>
  switch notification {
  | Types.Follow(_) | FollowBack(_) => true
  | _ => false
  }

let getFollowers = notification =>
  switch notification {
  | Types.Follow({actors}) => Types.asArray(actors)
  | FollowBack({actor}) => [actor]
  | _ => []
  }

module FollowedYouHeaderView = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    <NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.pyMd])}>
      <RescriptUi.Text
        accessibilityRole=#header style={Style.Array([RescriptUi.textMd, RescriptUi.fontBold])}
      >
        {React.string(
          translate(
            Lingui.msg({
              message: "Followed you",
              context: "Notifications section header",
              comment: "Heading of the Followers tab of notifications, above the list of people who followed you",
            }),
          ),
        )}
      </RescriptUi.Text>
    </NativeView>
  }
}

module PlainAvatar = {
  @react.component
  let make = (~profile: ProfileModeration.view) => {
    let moderation =
      ListQueryContext.useModerationOptsOption()->Option.map(opts =>
        ProfileModeration.ui(ProfileModeration.moderate(profile, opts), "avatar")
      )
    let kind = switch ProfileModeration.associated(profile) {
    | Some({labeler}) if JsValue.isTruthy(labeler) => #labeler
    | _ => #user
    }
    <Avatar.PreviewableAvatar
      size=Avatar.avatarSize profile moderation=?moderation kind hideLiveBadge=true
    />
  }
}

type detail = StarterPack(Types.starterPack) | SocialProof | Handle

module FollowerRow = {
  @react.component
  let make = (~profile, ~starterPack, ~isRead, ~testID) => {
    let theme = RescriptUi.useTheme()
    let {gtMobile} = RescriptUi.useBreakpoints()
    let queryClient = ReactQuery.useQueryClient()
    let name = NotificationText.useDisplayName(profile)
    let detail = switch starterPack {
    | Some(pack)
      if NotificationProfile.getStarterPackName(pack)->Option.mapOr(false, name => name !== "") =>
      StarterPack(pack)
    | _ if NotificationProfile.hasSocialProof(profile) => SocialProof
    | _ => Handle
    }
    <Root
      href={PostUi.makeProfileLink(profile, [])}
      isRead
      accessible=false
      onBeforePress={() => UnstableProfileCache.unstableCacheProfileView(queryClient, profile)}
      style={Style.Array([RescriptUi.alignCenter, RescriptUi.pySm])}
      testID
    >
      <PlainAvatar profile />
      <Root.ContentView
        style={switch detail {
        | SocialProof => RescriptUi.gap2xs
        | _ => RescriptUi.gap0
        }}
      >
        <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.flexShrink,
              RescriptUi.textMd,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text),
            ])}
          >
            {React.string(name)}
          </RescriptUi.Text>
          <ProfileBadges profile size=#sm style={Style.Array([RescriptUi.pl2xs])} />
        </NativeView>
        {switch detail {
        | StarterPack(starterPack) => <NotificationProfile.ViaStarterPackView starterPack />
        | SocialProof =>
          <NotificationProfile.SocialProofView profile variant={gtMobile ? #long : #short} />
        | Handle =>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(
              Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None),
            )}
          </RescriptUi.Text>
        }}
      </Root.ContentView>
      <Root.TrailingView>
        <NotificationProfile.FollowButtonView profile logContext=#NotificationFollowersTabRow />
      </Root.TrailingView>
    </Root>
  }
}

@react.component
let make = (~notification: Types.notificationView, ~profile) =>
  switch notification {
  | Follow({id, isRead, ?starterPack}) =>
    <FollowerRow profile starterPack isRead testID={"notification-follow-" ++ id} />
  | FollowBack({id, isRead, ?starterPack}) =>
    <FollowerRow profile starterPack isRead testID={"notification-followBack-" ++ id} />
  | _ => React.null
  }
