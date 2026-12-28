module Style = NativeStyle

module Primary = {
  @react.component
  let make = (~style=?, ~children) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      emoji=true
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        Style.Object(theme.atoms.text),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </RescriptUi.Text>
  }
}

let \"PrimaryText" = Primary.make

module Secondary = {
  @react.component
  let make = (~numberOfLines=?, ~style=?, ~children) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      emoji=true
      numberOfLines=?numberOfLines
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        Style.Object(theme.atoms.text_contrast_medium),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </RescriptUi.Text>
  }
}

let \"SecondaryText" = Secondary.make

module StrongText = {
  @react.component
  let make = (~children, ~style=?) =>
    <RescriptUi.Text
      emoji=true
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        RescriptUi.fontSemiBold,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </RescriptUi.Text>
}

let \"Strong" = StrongText.make

let useDisplayName = profile => {
  let opts = ListQueryContext.useModerationOptsOption()
  let moderation = switch opts {
  | Some(opts) =>
    Nullable.Value(ProfileModeration.ui(ProfileModeration.moderate(profile, opts), "displayName"))
  | None => Nullable.undefined
  }
  let name = DisplayNames.sanitizeDisplayName(
    ProfileModeration.displayName(profile)->Option.getOr(""),
    moderation,
  )
  name !== "" ? name : Handles.sanitizeHandle(ProfileModeration.handle(profile), None, None)
}

module NameLink = {
  @react.component
  let make = (~profile: ProfileModeration.view) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let name = useDisplayName(profile)
    <PostUi.ProfileHoverCard did={ProfileModeration.did(profile)} inline=true>
      <RescriptUi.InlineLinkText
        to={PostUi.makeProfileLink(profile, [])}
        label={translate(Lingui.msgTag`Go to ${Lingui.Text(name)}’s profile`)}
        disableMismatchWarning=true
        disableUnderline=true
        emoji=true
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          RescriptUi.fontSemiBold,
          Style.Object(theme.atoms.text),
          RescriptUi.web(
            Style.Object(
              dict{
                "direction": JsValue.toUnknown("ltr"),
                "unicodeBidi": JsValue.toUnknown("isolate"),
              },
            ),
          ),
        ])}
      >
        {React.string(Bidi.forceLTR(name))}
        <ProfileBadges profile size=#sm inline=true />
      </RescriptUi.InlineLinkText>
    </PostUi.ProfileHoverCard>
  }
}

let \"Name" = NameLink.make

@module("#/lib/strings/time") external niceDate: (Lingui.i18n, string) => string = "niceDate"

module TimestampText = {
  @react.component
  let make = (~date: string) => {
    let theme = RescriptUi.useTheme()
    let {i18n} = Lingui.useLingui()
    let color = switch RescriptUi.themeName(theme) {
    | "light" => RescriptUi.contrast400(theme.palette)
    | _ => RescriptUi.contrast500(theme.palette)
    }
    <TimeElapsed timestamp=date timeToString=UseTimeAgo.formatTimeAgo>
      {({timeElapsed}) =>
        <RescriptUi.Text
          title={niceDate(i18n, date)}
          style={Style.Array([
            RescriptUi.selfStart,
            RescriptUi.textSm,
            Style.Object(RescriptUi.textContrastLow(theme.atoms)),
            Style.Object(dict{"color": JsValue.toUnknown(color)}),
          ])}
        >
          {React.string(timeElapsed)}
        </RescriptUi.Text>}
    </TimeElapsed>
  }
}

let \"Timestamp" = TimestampText.make
