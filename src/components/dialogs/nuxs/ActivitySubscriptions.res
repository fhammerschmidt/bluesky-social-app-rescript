module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let \"ActivitySubscriptionsNUX" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  <NuxDialogUi.PlainOuter control onClose>
    <NuxDialogUi.Handle />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Introducing activity notifications`)}
      style={Style.Array([
        RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400.)})),
      ])}
      contentContainerStyle={NuxDialogUi.noPadding()}
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.overflowHidden,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "gap": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 16. : 24.),
              "paddingTop": Bindings.JsValue.toUnknown(NuxDialogUi.isWeb ? 24. : 48.),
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
        <Bindings.NativeView style={NuxDialogUi.featureBadge(t.palette.primary_100)}>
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
        <Bindings.NativeView style={Style.Array([RescriptUi.relative, RescriptUi.wFull])}>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.absolute,
              Style.Object(t.atoms.bg_contrast_25),
              Style.Object(RescriptUi.shadowMd(t.atoms)),
              Style.Object(
                dict{
                  "shadowOpacity": Bindings.JsValue.toUnknown(0.4),
                  "top": Bindings.JsValue.toUnknown(5.),
                  "bottom": Bindings.JsValue.toUnknown(0.),
                  "left": Bindings.JsValue.toUnknown("17%"),
                  "right": Bindings.JsValue.toUnknown("17%"),
                  "width": Bindings.JsValue.toUnknown("66%"),
                  "borderTopLeftRadius": Bindings.JsValue.toUnknown(40.),
                  "borderTopRightRadius": Bindings.JsValue.toUnknown(40.),
                },
              ),
            ])}
          />
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.overflowHidden,
              Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(398. /. 228.)}),
            ])}
          >
            <Bindings.ExpoImage.AccessibleAsset
              accessibilityIgnoresInvertColors=true
              source={Bindings.ExpoImage.requireAsset(
                "../../../../assets/images/activity_notifications_announcement.webp",
              )}
              style={Style.Array([
                RescriptUi.wFull,
                Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(398. /. 268.)}),
              ])}
              alt={l(
                Lingui.msgTag`A screenshot of a profile page with a bell icon next to the follow button, indicating the new activity notifications feature.`,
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
          NuxDialogUi.isWeb
            ? Style.Array([RescriptUi.ptXl, RescriptUi.gapXl, RescriptUi.pbSm])
            : Style.Array([RescriptUi.pt3xl, RescriptUi.gap3xl]),
        ])}
      >
        <Bindings.NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.alignCenter])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.text3xl,
              RescriptUi.leadingTight,
              RescriptUi.fontBold,
              RescriptUi.textCenter,
              NuxDialogUi.titleWidth(),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Get notified when someone posts"}))}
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
                message: "You can now choose to be notified when specific people post. If there’s someone you want timely updates from, go to their profile and find the new bell icon near the follow button.",
              }),
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {!NuxDialogUi.isWeb
          ? <NuxDialogUi.SolidButton
              label={l(Lingui.msgTag`Close`)}
              size=#large
              variant=#solid
              color=#primary
              onPress={() => BadgeUi.close(control)}
              style={Style.Array([
                RescriptUi.wFull,
                Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(280.)}),
              ])}
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Close"}))}
              </BadgeUi.ButtonText>
            </NuxDialogUi.SolidButton>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      <NuxDialogUi.Close />
    </NuxDialogUi.ScrollableInner>
  </NuxDialogUi.PlainOuter>
})
