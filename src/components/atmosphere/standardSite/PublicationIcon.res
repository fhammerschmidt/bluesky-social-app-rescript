module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type color = {color: string}
type themeAtoms = {text: color, text_inverted: color}
type appTheme = {atoms: themeAtoms}
@module("#/alf") external useTheme: unit => appTheme = "useTheme"
@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external alignCenter: Style.t = "align_center"
@module("#/alf") @scope("atoms") external justifyCenter: Style.t = "justify_center"
@module("#/alf") @scope("atoms") external textXs: Style.t = "text_xs"
@module("#/alf") @scope("atoms") external textXl: Style.t = "text_xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Profile.options> = "useModerationOpts"

module LogoAvatar = {
  type props = {
    noBorder: bool,
    @as("type") kind: [#labeler],
    size: float,
    avatar: string,
    extraAviStyle: Style.t,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module AuthorAvatar = {
  type props = {
    @as("type") kind: [#user],
    shape: [#square],
    noBorder: bool,
    size: float,
    avatar: string,
    extraAviStyle: Style.t,
    moderation: Nullable.t<Profile.ui>,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module MediaInsetBorder = {
  type props = {opaque: bool, style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}

module Text = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

// Below this size the standard radius and initial look too large.
let smallSize = 28.0

@react.component
let make = (
  ~view: PublicationUtils.publication,
  ~size: float,
  ~author: Nullable.t<Profile.view>,
) => {
  let t = useTheme()
  let moderationOpts = useModerationOpts()
  let theme = PublicationUtils.getPublicationTheme(view)
  let rounded = size < smallSize ? roundedXs : roundedSm
  let insetBorder = () => <MediaInsetBorder opaque={true} style={Style.Array([rounded])} />
  let fallback = () => {
    let bg = switch theme {
    | Some(theme) => theme.accent
    | None => t.atoms.text.color
    }
    let fg = switch theme {
    | Some(theme) => theme.accentForeground
    | None => t.atoms.text_inverted.color
    }
    <View
      style={Style.Array([
        alignCenter,
        justifyCenter,
        rounded,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size),
            "height": JsValue.toUnknown(size),
            "backgroundColor": JsValue.toUnknown(bg),
          },
        ),
      ])}
    >
      <Text
        style={Style.Array([
          size < smallSize ? textXs : textXl,
          fontBold,
          Style.Object(dict{"color": JsValue.toUnknown(fg)}),
        ])}
      >
        {React.string(view.title->Array.fromString->Array.get(0)->Option.getOr(""))}
      </Text>
      {insetBorder()}
    </View>
  }
  switch view.logo {
  | Nullable.Value(logo) if JsValue.isTruthy(logo) =>
    <View>
      <LogoAvatar
        noBorder={true} kind={#labeler} size={size} avatar={logo} extraAviStyle={rounded}
      />
      {insetBorder()}
    </View>
  | _ =>
    switch author {
    | Nullable.Value(author) if JsValue.isTruthy(author) =>
      switch author->Profile.avatar {
      | Nullable.Value(avatar) if JsValue.isTruthy(avatar) =>
        let moderation = switch moderationOpts {
        | Nullable.Value(opts) if JsValue.isTruthy(opts) =>
          Nullable.make(Profile.moderate(author, opts)->Profile.ui("avatar"))
        | _ => Nullable.undefined
        }
        <View>
          <AuthorAvatar
            kind={#user}
            shape={#square}
            noBorder={true}
            size={size}
            avatar={avatar}
            extraAviStyle={rounded}
            moderation={moderation}
          />
          {insetBorder()}
        </View>
      | _ => fallback()
      }
    | _ => fallback()
    }
  }
}

let \"PublicationIcon" = make
