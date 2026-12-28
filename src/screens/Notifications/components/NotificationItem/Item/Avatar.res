module Style = NativeStyle

type badgeTone = [#follow | #conversation | #activity | #neutral]
type glyph = [#like | #repost | #likeViaRepost | #repostViaRepost | #follow | #activity]
let activityOrange = "#F26022"
let conversationPurple = "#8679FC"
let avatarSize = 42.0
let badgeSize = 20.0
let badgeRing = 2.0
let \"AVATAR_SIZE" = avatarSize

let slotSize = Style.Object(
  dict{
    "width": JsValue.toUnknown(avatarSize),
    "height": JsValue.toUnknown(avatarSize + 4.0 + badgeRing),
  },
)

let badgePosition = Style.Object(
  dict{
    "end": JsValue.toUnknown(-(2.0 + badgeRing)),
    "bottom": JsValue.toUnknown(0.0),
  },
)

let ringStyle = ringColor => Style.Array([
  RescriptUi.absolute,
  RescriptUi.roundedFull,
  badgePosition,
  Style.Object(
    dict{"padding": JsValue.toUnknown(badgeRing), "backgroundColor": JsValue.toUnknown(ringColor)},
  ),
])

module PreviewableAvatar = {
  type props = {
    size: float,
    profile: ProfileModeration.view,
    moderation?: ProfileModeration.ui,
    @as("type") kind: [#labeler | #user],
    hideLiveBadge: bool,
    disableNavigation?: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

@react.component
let make = (
  ~profile: ProfileModeration.view,
  ~icon: option<TEMPLATE.icon>=?,
  ~tone: badgeTone=#follow,
) => {
  let theme = RescriptUi.useTheme()
  let ringColor = Root.useItemBackgroundColor()
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let moderation = moderationOpts->Option.map(opts => ProfileModeration.moderate(profile, opts))
  let badgeColor = switch tone {
  | #follow => theme.palette.primary_500
  | #conversation => conversationPurple
  | #activity => activityOrange
  | #neutral => RescriptUi.contrast500(theme.palette)
  }
  let kind = switch ProfileModeration.associated(profile) {
  | Some({labeler}) if JsValue.isTruthy(labeler) => #labeler
  | _ => #user
  }
  <NativeView
    style={Style.Array([slotSize, icon->Option.isNone ? RescriptUi.justifyCenter : Style.False])}
  >
    <PreviewableAvatar
      size=avatarSize
      profile
      moderation=?{moderation->Option.map(m => ProfileModeration.ui(m, "avatar"))}
      kind
      hideLiveBadge=true
    />
    {switch icon {
    | None => ReactElements.falseNode
    | Some(icon) =>
      <NativeView style={ringStyle(ringColor)}>
        <NativeView
          style={Style.Array([
            RescriptUi.roundedFull,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(badgeSize),
                "height": JsValue.toUnknown(badgeSize),
                "backgroundColor": JsValue.toUnknown(badgeColor),
              },
            ),
          ])}
        >
          {React.jsx(
            icon,
            dict{
              "size": JsValue.toUnknown("xs"),
              "fill": JsValue.toUnknown(RescriptUi.white(theme.palette)),
            },
          )}
        </NativeView>
      </NativeView>
    }}
  </NativeView>
}

let \"Avatar" = make

@module("#/components/icons/common") @scope("sizes") external iconSize: float = "xl"

let iconSlot = Style.Array([
  RescriptUi.alignEnd,
  Style.Object(
    dict{
      "width": JsValue.toUnknown(avatarSize),
      "marginTop": JsValue.toUnknown((AvatarRow.previewAvatarSize - iconSize) / 2.0),
    },
  ),
])

module GlyphIcon = {
  @react.component
  let make = (~glyph: glyph) => {
    let theme = RescriptUi.useTheme()
    let (icon, fill) = switch glyph {
    | #like => (
        SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
        RescriptUi.pink(theme.palette),
      )
    | #repost => (
        SvgIconRepost.\"Repost_Stroke2_Corner3_Rounded",
        RescriptUi.positive500(theme.palette),
      )
    | #likeViaRepost => (
        SvgIconLikeRepost.\"LikeRepost_Stroke2_Corner2_Rounded",
        RescriptUi.pink(theme.palette),
      )
    | #repostViaRepost => (
        SvgIconRepost.\"RepostRepost_Stroke2_Corner2_Rounded",
        RescriptUi.positive500(theme.palette),
      )
    | #follow => (SvgIconPerson.\"PersonPlus_Filled_Corner2_Rounded", theme.palette.primary_500)
    | #activity => (SvgIconBellRinging.\"BellRinging_Filled_Corner0_Rounded", activityOrange)
    }
    React.jsx(icon, dict{"size": JsValue.toUnknown("xl"), "fill": JsValue.toUnknown(fill)})
  }
}

module GlyphView = {
  @react.component
  let make = (~glyph: glyph) =>
    <NativeView style=iconSlot>
      <GlyphIcon glyph />
    </NativeView>
}

let \"Icon" = GlyphView.make

module AvatarPlaceholder = {
  @react.component
  let make = () => {
    let ringColor = Root.useItemBackgroundColor()
    <NativeView style=slotSize>
      <Skeleton.Round size=avatarSize />
      <NativeView style={ringStyle(ringColor)}>
        <Skeleton.Round blend=true size=badgeSize />
      </NativeView>
    </NativeView>
  }
}

let \"AvatarSkeleton" = AvatarPlaceholder.make

module IconPlaceholder = {
  @react.component
  let make = () =>
    <NativeView style=iconSlot>
      <Skeleton.Round size=iconSize />
    </NativeView>
}

let \"IconSkeleton" = IconPlaceholder.make
