module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Animated = Bindings.Reanimated
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView
module Ui = RescriptUi

type layout = {size: float, x: float, y: float, zIndex?: float, border?: bool}

type props = {
  animate?: bool,
  profiles: array<Profile.view>,
  self?: bool,
  size?: float,
  count?: float,
}

type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/cache/profile-shadow")
external useMaybeProfileShadow: option<Profile.view> => option<Profile.view> =
  "useMaybeProfileShadow"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => option<Profile.options> = "useModerationOpts"

@module("#/alf") @scope("atoms") external p2xs: Style.t = "p_2xs"
@module("#/alf") @scope("atoms") external flexGrow0: Style.t = "flex_grow_0"
@get external invertedText: Ui.themeAtoms => Ui.colorAtom = "text_inverted"
@get external bgContrast200: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_200"

module UserAvatar = {
  type props = {
    avatar: Nullable.t<string>,
    size: float,
    @as("type") kind: [#user],
    hideLiveBadge: bool,
    noBorder: bool,
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

type placeholderProps = {size: float}

let \"AvatarPlaceholder" = (props: placeholderProps) => {
  let t = Ui.useTheme()
  let size = props.size
  <View
    style={Style.Array([
      Ui.alignCenter,
      Ui.justifyCenter,
      Ui.roundedFull,
      Style.Object(t.atoms->bgContrast200),
      Style.Object(dict{"width": JsValue.toUnknown(size), "height": JsValue.toUnknown(size)}),
    ])}
  >
    {React.jsx(
      SvgIconPerson.\"Person_Filled_Corner2_Rounded",
      dict{
        "width": JsValue.toUnknown(size *. 0.5),
        "height": JsValue.toUnknown(size *. 0.5),
        "fill": JsValue.toUnknown(t.atoms->invertedText->Ui.color),
      },
    )}
  </View>
}

let \"AvatarPlaceholder" = React.component(\"AvatarPlaceholder")

type bubbleProps = {
  profile: option<Profile.view>,
  scale: Animated.sharedValue<float>,
  size: float,
  x: float,
  y: float,
  zIndex: option<float>,
  includeProfileBorder: option<bool>,
}

let \"AvatarBubble" = (props: bubbleProps) => {
  let t = Ui.useTheme()
  let {x, y, scale} = props
  let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "transform": JsValue.toUnknown([
        dict{"translateX": x},
        dict{"translateY": y},
        dict{"scale": scale->Animated.get},
      ]),
    },
  ))
  let profile = useMaybeProfileShadow(props.profile)
  let moderationOpts = useModerationOpts()
  <Animated.View
    style={Style.Array([
      Ui.absolute,
      Ui.roundedFull,
      flexGrow0,
      switch props.includeProfileBorder {
      | Some(true) =>
        Style.Object(
          dict{
            "borderColor": JsValue.toUnknown(t.atoms->invertedText->Ui.color),
            "borderWidth": JsValue.toUnknown(2.0),
          },
        )
      | Some(false) => Style.False
      | None => Style.Undefined
      },
      switch props.zIndex {
      | Some(zIndex) => Style.Object(dict{"zIndex": JsValue.toUnknown(zIndex)})
      | None => Style.False
      },
      animatedStyle,
    ])}
  >
    {switch (profile, moderationOpts) {
    | (Some(profile), Some(moderationOpts)) =>
      <UserAvatar
        avatar={profile->Profile.avatar}
        size=props.size
        kind=#user
        hideLiveBadge=true
        noBorder=true
        moderation={Profile.moderate(profile, moderationOpts)->Profile.ui("avatar")}
      />
    | _ => React.jsx(\"AvatarPlaceholder", {size: props.size})
    }}
  </Animated.View>
}

let \"AvatarBubble" = React.component(\"AvatarBubble")

let getLayouts = count =>
  if count == 3.0 {
    [{size: 68.0, x: -2.0, y: -2.0}, {size: 56.0, x: 38.0, y: 62.0}, {size: 46.0, x: 71.0, y: 18.0}]
  } else if count >= 4.0 {
    [
      {size: 68.0, x: -2.0, y: -2.0},
      {size: 56.0, x: 60.0, y: 49.0},
      {size: 42.0, x: 14.0, y: 74.0},
      {size: 32.0, x: 72.0, y: 9.0},
    ]
  } else {
    [
      {size: 76.0, x: -2.0, y: -2.0, zIndex: 20.0, border: true},
      {size: 76.0, x: 42.0, y: 42.0, zIndex: 10.0, border: true},
    ]
  }

let \"AvatarBubbles" = (props: props) => {
  let animate = props.animate->Option.getOr(false)
  let self = props.self->Option.getOr(false)
  let size = props.size->Option.getOr(120.0)
  let {currentAccount} = useSession()
  let profiles =
    !self && props.profiles->Array.length > 2
      ? props.profiles->Array.filter(profile =>
          Some(profile->Profile.did) !==
            currentAccount->Nullable.toOption->Option.map(account => account.did)
        )
      : props.profiles
  let bubbleCount = Math.max(profiles->Array.length->Int.toFloat, props.count->Option.getOr(0.0))
  let scale = size /. 120.0
  let marginOffset = size < 120.0 ? -2.0 : 0.0
  let initialValue = animate ? 0.0 : 1.0
  let p0 = Animated.useSharedValue(initialValue)
  let p1 = Animated.useSharedValue(initialValue)
  let p2 = Animated.useSharedValue(initialValue)
  let p3 = Animated.useSharedValue(initialValue)
  React.useEffect5(() => {
    if animate {
      let animateBubble = (p, i) => {
        p->Animated.set(0.0)
        p->Animated.set(
          Animated.withDelay(
            500.0 +. i *. 100.0,
            Animated.withTimingEasing(
              1.0,
              {duration: 250.0, easing: Animated.out(Animated.back(1.75))},
            ),
          ),
        )
      }
      animateBubble(p0, 0.0)
      animateBubble(p1, 1.0)
      animateBubble(p2, 2.0)
      animateBubble(p3, 3.0)
    }
    None
  }, (animate, p0, p1, p2, p3))
  let scales = [p0, p1, p2, p3]
  let layouts = getLayouts(bubbleCount)
  <Animated.View
    style={Style.Array([
      p2xs,
      Style.Object(dict{"height": JsValue.toUnknown(size), "width": JsValue.toUnknown(size)}),
    ])}
  >
    <View
      style={Style.Object(
        dict{
          "marginTop": JsValue.toUnknown(marginOffset),
          "marginLeft": JsValue.toUnknown(marginOffset),
          "transform": JsValue.toUnknown([dict{"scale": scale}]),
          "transformOrigin": JsValue.toUnknown("top left"),
        },
      )}
    >
      {React.array(
        layouts->Array.mapWithIndex((layout, i) =>
          React.jsxKeyed(
            \"AvatarBubble",
            {
              profile: profiles->Array.get(i),
              scale: scales->Array.getUnsafe(i),
              size: layout.size,
              x: layout.x,
              y: layout.y,
              zIndex: layout.zIndex,
              includeProfileBorder: layout.border,
            },
            ~key=Int.toString(i),
            (),
          )
        ),
      )}
    </View>
  </Animated.View>
}

let \"AvatarBubbles" = React.component(\"AvatarBubbles")
let make = \"AvatarBubbles"
