module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e &&
  NuxUtils.isExistingUserAsOf("2026-01-16T00:00:00.000Z", props.currentProfile.createdAt) &&
  !NuxDialogUi.featureEnabled(props.features, NuxDialogUi.liveNowBetaDisable(props.features))
)

let \"LiveNowBetaDialog" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  let shadowColor = React.useMemo1(() =>
    RescriptUi.selectThemeColor(
      RescriptUi.themeName(t),
      {
        light: RescriptUi.alpha(RescriptUi.primary900(t.palette), 0.4),
        dark: RescriptUi.alpha(RescriptUi.primary25(t.palette), 0.4),
        dim: RescriptUi.alpha(RescriptUi.primary25(t.palette), 0.4),
      },
    )
  , [t])
  <NuxDialogUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <NuxDialogUi.Handle fill={RescriptUi.primary700(t.palette)} />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Show when you’re live`)}
      style={NuxDialogUi.headerMaxWidth()}
      contentContainerStyle={NuxDialogUi.noPadding()}
    >
      <Bindings.NativeView style={NuxDialogUi.marketingHeader()}>
        <Bindings.ExpoLinearGradient.Background
          colors={[t.palette.primary_100, RescriptUi.alpha(t.palette.primary_100, 0.)]}
          locations={[0., 1.]}
          start={{x: 0., y: 0.}}
          end={{x: 0., y: 1.}}
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        />
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
        >
          {React.jsx(
            SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded",
            dict{
              "fill": Bindings.JsValue.toUnknown(RescriptUi.primary700(t.palette)),
              "size": Bindings.JsValue.toUnknown("sm"),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontSemiBold,
              Style.Object(
                dict{"color": Bindings.JsValue.toUnknown(RescriptUi.primary700(t.palette))},
              ),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Beta Feature"}))}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <Bindings.NativeView style={NuxDialogUi.previewContainer()}>
          <Bindings.NativeView
            style={NuxDialogUi.previewFrame(
              652. /. 211.,
              NuxDialogUi.isWeb
                ? NuxDialogUi.webShadow(shadowColor)
                : NuxDialogUi.nativeShadow(t, Some(shadowColor)),
            )}
          >
            <Bindings.ExpoImage.AccessibleAsset
              accessibilityIgnoresInvertColors=true
              source={Bindings.ExpoImage.requireAsset(
                "../../../../assets/images/live_now_beta.webp",
              )}
              style={NuxDialogUi.previewAssetStyle(652. /. 211.)}
              alt={l(
                Lingui.msg({
                  message: `A screenshot of a post from @esb.lol, showing the user is currently livestreaming content on Twitch. The post reads: "Hello! I'm live on Twitch, and I'm testing Bluesky's latest feature too!"`,
                  comment: "Contains a post that originally appeared in English. Consider translating the post text if it makes sense in your language, and noting that the post was translated from English.",
                }),
              )}
              useAppleWebpCodec=true
            />
          </Bindings.NativeView>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.pxXl,
          RescriptUi.gap2xl,
          RescriptUi.pbSm,
        ])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.alignCenter])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.text3xl,
              RescriptUi.leadingTight,
              RescriptUi.fontBold,
              RescriptUi.textCenter,
              Style.Object(
                dict{
                  "fontSize": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 28. : 32.),
                  "maxWidth": Bindings.JsValue.toUnknown(360.),
                },
              ),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Show when you’re live"}))}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              RescriptUi.textCenter,
              NuxDialogUi.descriptionWidth(),
            ])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: "Streaming on Twitch? Set your live status on Bluesky to add a badge to your avatar. Tapping it takes people straight to your stream.",
              }),
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {!NuxDialogUi.isWeb
          ? <NuxDialogUi.Button
              label={l(Lingui.msgTag`Close`)}
              size=#large
              color=#primary
              onPress={() => BadgeUi.close(control)}
              style={Style.Array([RescriptUi.wFull])}
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Close"}))}
              </BadgeUi.ButtonText>
            </NuxDialogUi.Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      <NuxDialogUi.Close />
    </NuxDialogUi.ScrollableInner>
  </NuxDialogUi.Outer>
})
