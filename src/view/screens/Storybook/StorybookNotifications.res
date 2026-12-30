module Style = NativeStyle
module Ui = RescriptUi
type readState = [#fixture | #unread | #read]

// Existing offline SDK fixture remains the independent test oracle.
@module("#/state/queries/notifications/grouped/__fixtures__")
external createFixture: unit => RescriptAtproto.Notification.response =
  "createGroupedNotificationsFixture"

@module("#/state/queries/notifications/grouped/__fixtures__")
external viewerDid: string = "VIEWER_DID"

// Every notification row, including the follower-specific projection.
@react.component
let make = () => {
  let theme = Ui.useTheme()
  let (readState, setReadState) = ReactState.useVariantState((#fixture: readState))
  let ({GroupedNotificationTypes.notifications: notifications}, _) = React.useState(() =>
    Hydrate.hydratePage(createFixture(), {viewerDid: viewerDid})
  )
  let groupStyle = Style.Array([
    Ui.border,
    Ui.roundedMd,
    Ui.overflowHidden,
    Style.Object(theme.atoms.border_contrast_low),
  ])
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.H1View>{React.string("Notifications")}</Typography.H1View>
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm])}>
      {([#fixture, #unread, #read]: array<readState>)
      ->Array.map(state => {
        let label = (state :> string)
        <Button
          key=label
          label
          size=#small
          color={readState === state ? #primary : #secondary}
          onPress={_ => setReadState(state)}
        >
          <Button.Text>{React.string(label)}</Button.Text>
        </Button>
      })
      ->React.array}
    </NativeView>
    <NativeView style=groupStyle>
      {notifications
      ->Array.mapWithIndex((notification, index) =>
        <NotificationItem
          key={GroupedNotificationSelect.id(notification)}
          hasDivider={index > 0}
          notification={readState === #fixture
            ? notification
            : GroupedNotificationSelect.copyRead(notification, readState === #read)}
        />
      )
      ->React.array}
    </NativeView>
    <Ui.Heading3>{React.string("Followers tab")}</Ui.Heading3>
    <NativeView style=groupStyle>
      <NotificationFollowerKinds.FollowedYouHeaderView />
      {notifications
      ->Array.filter(NotificationItem.isFollowerNotification)
      ->Array.flatMap(notification =>
        NotificationItem.getFollowers(notification)->Array.map(profile =>
          <NotificationFollowerKinds
            key={`${GroupedNotificationSelect.id(notification)}-${ProfileModeration.did(profile)}`}
            notification
            profile
          />
        )
      )
      ->React.array}
    </NativeView>
  </NativeView>
}

let \"Notifications" = make
