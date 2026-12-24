module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e &&
  NuxDialogUi.isNative &&
  NuxUtils.isExistingUserAsOf("2026-02-05T00:00:00.000Z", props.currentProfile.createdAt)
)

let \"DraftsAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  <NuxDialogUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <NuxDialogUi.Handle fill={RescriptUi.primary400(t.palette)} />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Introducing drafts`)}
      style={NuxDialogUi.headerMaxWidth()}
      contentContainerStyle={NuxDialogUi.noPadding()}
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.overflowHidden,
          Style.Object(
            dict{
              "paddingTop": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 24. : 40.),
              "borderTopLeftRadius": Bindings.JsValue.toUnknown(
                NuxDialogUi.borderRadius(RescriptUi.roundedMd),
              ),
              "borderTopRightRadius": Bindings.JsValue.toUnknown(
                NuxDialogUi.borderRadius(RescriptUi.roundedMd),
              ),
            },
          ),
        ])}
      >
        <Bindings.ExpoLinearGradient.Background
          colors={[t.palette.primary_100, RescriptUi.primary200(t.palette)]}
          locations={[0., 1.]}
          start={{x: 0., y: 0.}}
          end={{x: 0., y: 1.}}
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        />
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapXs,
            Style.Object(dict{"marginBottom": Bindings.JsValue.toUnknown(-12.)}),
          ])}
        >
          {React.jsx(
            SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded",
            dict{
              "fill": Bindings.JsValue.toUnknown(RescriptUi.primary800(t.palette)),
              "size": Bindings.JsValue.toUnknown("sm"),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontSemiBold,
              Style.Object(
                dict{"color": Bindings.JsValue.toUnknown(RescriptUi.primary800(t.palette))},
              ),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "New Feature"}))}
          </RescriptUi.Text>
        </Bindings.NativeView>
        <Bindings.ExpoImage.AccessibleAsset
          accessibilityIgnoresInvertColors=true
          source={Bindings.ExpoImage.requireAsset(
            "../../../../assets/images/drafts_announcement_nux.webp",
          )}
          style={Style.Array([
            RescriptUi.wFull,
            Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(393. /. 226.)}),
          ])}
          alt={l(
            Lingui.msg({
              message: `A screenshot of the post composer with a new button next to the post button that says "Drafts", with a rainbow firework effect. Below, the text in the composer reads "Hey, did you hear the news? Bluesky has drafts now!!!".`,
              comment: "Contains a post that originally appeared in English. Consider translating the post text if it makes sense in your language, and noting that the post was translated from English.",
            }),
          )}
          useAppleWebpCodec=true
        />
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.pxXl,
          RescriptUi.ptXl,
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
              NuxDialogUi.titleWidth(),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Drafts"}))}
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
                message: "Not ready to hit post? Keep your best ideas in Drafts until the timing is just right.",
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
                {Lingui.trans(Lingui.msg({message: "Finally!"}))}
              </BadgeUi.ButtonText>
            </NuxDialogUi.Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      <NuxDialogUi.Close />
    </NuxDialogUi.ScrollableInner>
  </NuxDialogUi.Outer>
})
