module Style = NativeStyle
module Ui = RescriptUi

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let openAppLink = UseOpenLink.useOpenLink(Some({preferNativeApp: true}))
  let sectionStyle = Style.Array([Ui.gapMd, Ui.alignStart])
  <NativeView style=sectionStyle>
    <Typography.H1View>{React.string("Links")}</Typography.H1View>
    <NativeView style=sectionStyle>
      <Link.InlineText
        label="foo" to={LinkBehavior.Path("https://google.com")} style={Style.Array([Ui.textLg])}
      >
        {React.string("https://google.com")}
      </Link.InlineText>
      <Link.InlineText
        label="foo" to={LinkBehavior.Path("https://google.com")} style={Style.Array([Ui.textLg])}
      >
        {React.string("External with custom children (google.com)")}
      </Link.InlineText>
      <Link.InlineText
        label="foo"
        to={LinkBehavior.Path("https://bsky.social")}
        style={Style.Array([Ui.textMd, Style.Object(theme.atoms.text_contrast_low)])}
      >
        {React.string("Internal (bsky.social)")}
      </Link.InlineText>
      <Link.InlineText
        label="foo"
        to={LinkBehavior.Path("https://bsky.app/profile/bsky.app")}
        style={Style.Array([Ui.textMd])}
      >
        {React.string("Internal (bsky.app)")}
      </Link.InlineText>
      <Link
        variant=#solid
        color=#primary
        size=#large
        label="View @bsky.app's profile"
        to={LinkBehavior.Path("https://bsky.app/profile/bsky.app")}
      >
        <Button.Text>{React.string("Link as a button")}</Button.Text>
      </Link>
      <Link
        label="View @bsky.app's profile" to={LinkBehavior.Path("https://bsky.app/profile/bsky.app")}
      >
        <NativeView
          style={Style.Array([
            Ui.flexRow,
            Ui.alignCenter,
            Ui.gapMd,
            Ui.roundedMd,
            Ui.pMd,
            Style.Object(theme.atoms.bg_contrast_25),
          ])}
        >
          <NativeView
            style={Style.Array([
              Style.Object(dict{"width": JsValue.toUnknown(32.), "height": JsValue.toUnknown(32.)}),
              Ui.roundedFull,
              Style.Object(theme.atoms.bg_contrast_200),
            ])}
          />
          <Typography.TextView>{React.string("View @bsky.app's profile")}</Typography.TextView>
        </NativeView>
      </Link>
    </NativeView>
    <NativeView style=sectionStyle>
      <Ui.Heading2>{React.string("Native app links")}</Ui.Heading2>
      <Typography.TextView>
        {React.string(
          "On iOS and Android, try the installed app before browser consent or the saved browser preference. If no app handles the link, use the normal browser flow. Requires a native rebuild.",
        )}
      </Typography.TextView>
      <Button
        testID="storybookAppLinkGrain"
        label="Open Grain gallery"
        color=#primary
        size=#large
        onPress={_ =>
          UseOpenLink.openOne(
            openAppLink,
            "https://grain.social/profile/esb.lol/gallery/3mx3sn672gljc",
          )}
      >
        <Button.Text>{React.string("View on Grain")}</Button.Text>
      </Button>
      <Button
        testID="storybookAppLinkYouTube"
        label="Open YouTube video"
        color=#primary
        size=#large
        onPress={_ =>
          UseOpenLink.openOne(
            openAppLink,
            "https://www.youtube.com/watch?v=_WCAOL7UsXM&list=RD_WCAOL7UsXM&start_radio=1",
          )}
      >
        <Button.Text>{React.string("Watch on YouTube")}</Button.Text>
      </Button>
    </NativeView>
  </NativeView>
}

let \"Links" = make
