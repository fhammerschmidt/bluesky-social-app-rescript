module Style = NativeStyle

let styles = BottomBarStyles.styles

let bgBorder = (theme: RescriptUi.theme, hideBorder) =>
  if hideBorder {
    Style.Object(dict{"borderColor": JsValue.toUnknown(RescriptUi.backgroundColor(theme.atoms.bg))})
  } else {
    Style.Object(theme.atoms.border_contrast_low)
  }

type badge = Count(string) | Dot | NoBadge

let badge = (notificationCount, hasNew) =>
  switch notificationCount {
  | Some(count) if count !== "" => Count(count)
  | _ => hasNew->Option.getOr(false) ? Dot : NoBadge
  }

let icon = (icon: TEMPLATE.icon, ~width, ~style, ~testID=?, ~ariaHidden=?, ()) => {
  let props = dict{"width": JsValue.toUnknown(width), "style": JsValue.toUnknown(style)}
  testID->Option.forEach(testID => props->Dict.set("testID", JsValue.toUnknown(testID)))
  ariaHidden->Option.forEach(hidden => props->Dict.set("aria-hidden", JsValue.toUnknown(hidden)))
  React.jsx(icon, props)
}

let iconStyle = (theme: RescriptUi.theme, position) => Style.Array([
  styles.ctrlIcon,
  Style.Object(theme.atoms.text),
  position,
])

let useProfile = (account: option<SessionAccount.t>) =>
  ProfileQueries.useProfileQuery({
    did: account->Option.map(account => account.PersistedSchema.did),
  })->ReactQuery.fullNullableData

let isLabeler = profile =>
  profile
  ->Nullable.toOption
  ->Option.flatMap(ProfileModeration.associated)
  ->Option.mapOr(false, value => value.labeler->Nullable.toOption->Option.getOr(false))

let avatar = profile =>
  switch profile {
  | Nullable.Value(profile) => ProfileModeration.avatar(profile)
  | _ => Nullable.undefined
  }

let avatarKind = (isLabeler: bool): AvatarReadOnly.kind => isLabeler ? #labeler : #user

let profileFrame = (theme: RescriptUi.theme, ~isLabeler, ~active, ~live: option<bool>) => {
  let border = dict{"borderColor": JsValue.toUnknown(RescriptUi.color(theme.atoms.text))}
  live->Option.forEach(live => border->Dict.set("borderWidth", JsValue.toUnknown(live ? 0. : 1.)))
  Style.Array([
    styles.ctrlIcon,
    isLabeler ? styles.profileIconSquare : styles.profileIcon,
    active
      ? Style.Array([isLabeler ? styles.onProfileSquare : styles.onProfile, Style.Object(border)])
      : Style.False,
  ])
}

type navItem = [#home | #search | #chat | #notifications | #profile]
type navMetric = {item: navItem, surface: [#bottomBar]}
@send external navClick: (PostUi.analytics, @as("nav:click") _, navMetric) => unit = "metric"

@send external openMenu: ConvoUi.menuControl => unit = "open"
@module("#/lib/demo") external demoAvatar: string = "BOTTOM_BAR_AVI"

let badgeBackground = (theme: RescriptUi.theme) => Style.Object(
  dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_500)},
)

@inline(never)
let chatCapHint = (translate, numUnreadMessages: ListConversations.unread) =>
  translate(
    Lingui.msg({
      message: Lingui.macroTemplate`${Lingui.Text(
        numUnreadMessages.numUnread->Option.getUnsafe,
      )} unread items`,
      comment: "Accessibility hint for the bottom bar chat icon when the number of unread messages exceeds the cap, with the + symbol already included – for example, 99+ unread items",
    }),
  )

@inline(never)
let pluralInput = value =>
  switch value {
  | Some(value) => Lingui.StringCount(value)
  | None => Lingui.NumericCount(0.)
  }

let chatHint = (translate, numUnreadMessages: ListConversations.unread, disabled) =>
  if disabled || numUnreadMessages.count <= 0. {
    ""
  } else if numUnreadMessages.numUnread->Option.mapOr(false, value => String.includes(value, "+")) {
    chatCapHint(translate, numUnreadMessages)
  } else {
    translate(
      Lingui.msg({
        message: Lingui.pluralCount(
          pluralInput(numUnreadMessages.numUnread),
          {one: "# unread item", other: "# unread items"},
        ),
      }),
    )
  }

let notificationsHint = (translate, numUnreadNotifications) =>
  if numUnreadNotifications === "" {
    ""
  } else {
    translate(
      Lingui.msg({
        message: Lingui.pluralCount(
          pluralInput(Some(numUnreadNotifications)),
          {one: "# unread item", other: "# unread items"},
        ),
      }),
    )
  }

let webCountLabel = (translate, notificationCount) =>
  translate(
    Lingui.msg({
      message: Lingui.macroTemplate`${Lingui.Text(
        Lingui.pluralCount(
          Lingui.StringCount(notificationCount),
          {one: "# unread item", other: "# unread items"},
        ),
      )}`,
    }),
  )
