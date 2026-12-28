module Style = NativeStyle

module Feature = {
  @react.component
  let make = (~icon: React.component<dict<unknown>>, ~color, ~title, ~description) => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignStart, RescriptUi.gapMd])}>
      <NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          RescriptUi.roundedMd,
          Style.Object(dict{"width": JsValue.toUnknown(40.0), "height": JsValue.toUnknown(40.0)}),
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.inset0,
            RescriptUi.roundedMd,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(color),
                "opacity": JsValue.toUnknown(RescriptUi.themeName(theme) === "light" ? 0.12 : 0.22),
              },
            ),
          ])}
        />
        {React.jsx(icon, dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(color)})}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
        >
          {React.string(title)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {React.string(description)}
        </RescriptUi.Text>
      </NativeView>
    </NativeView>
  }
}

// Purple and green are outside the theme palette. The tile uses the icon
// color at low opacity so it works in light and dark.
let purple = "#7C5CFF"
let green = "#14B88A"

@react.component
let make = (~control) => {
  let {translate: l} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  <BadgeUi.DialogOuter control testID="aboutAtmosphereDialog">
    <BadgeUi.Handle />
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`What is the Atmosphere?`)}
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(500.0)})),
      ])}
      contentContainerStyle={Style.Array([RescriptUi.px0, RescriptUi.pt0, RescriptUi.pbSm])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.px2xl,
          RescriptUi.pb2xl,
          RescriptUi.gapSm,
          Style.Object(dict{"paddingTop": JsValue.toUnknown(AppEnv.isWeb ? 34.0 : 40.0)}),
        ])}
      >
        <AtmosphereBackground />
        <RescriptUi.Text
          role=#heading
          style={Style.Array([
            RescriptUi.text3xl,
            RescriptUi.fontBold,
            RescriptUi.leadingTight,
            RescriptUi.web(RescriptUi.pr4xl),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "What is the Atmosphere?"}))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {Lingui.trans(
            Lingui.msg({
              message: "An open network of connected apps. Bluesky is one of them, so you’re already part of it! Welcome to the social internet :)",
            }),
          )}
        </RescriptUi.Text>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.px2xl, RescriptUi.pb2xl, RescriptUi.gap2xl])}>
        <NativeView style={Style.Array([RescriptUi.gapXl])}>
          <Feature
            icon={SvgIconPerson.\"Person_Stroke2_Corner0_Rounded"}
            color=theme.palette.primary_500
            title={l(Lingui.msgTag`One account, many apps`)}
            description={l(
              Lingui.msgTag`Use your Bluesky account to try apps for blogging, photos, livestreams and more. No starting over.`,
            )}
          />
          <Feature
            icon={SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"}
            color=purple
            title={l(Lingui.msgTag`Your stuff stays yours`)}
            description={l(
              Lingui.msgTag`Built on the AT Protocol, so your identity, connections and posts aren’t locked inside one platform.`,
            )}
          />
          <Feature
            icon={SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded"}
            color=green
            title={l(Lingui.msgTag`Start exploring here`)}
            description={l(
              Lingui.msgTag`Discover apps, see what people are making, and keep up with people you follow.`,
            )}
          />
        </NativeView>
        <NativeView style={Style.Array([RescriptUi.gapSm])}>
          <BadgeUi.DialogButton
            label={l(Lingui.msgTag`Got it`)}
            color=#primary
            size=#large
            testID="aboutAtmosphereDialogOkay"
            onPress={() => BadgeUi.close(control)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Got it"}))}</BadgeUi.ButtonText>
          </BadgeUi.DialogButton>
          <BlogPostButton testID="aboutAtmosphereDialogBlogPost" />
        </NativeView>
      </NativeView>
      <BadgeUi.Close />
    </BadgeUi.DialogScrollableInner>
  </BadgeUi.DialogOuter>
}

let \"AboutAtmosphereDialog" = make
