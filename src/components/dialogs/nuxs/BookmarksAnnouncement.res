module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let \"BookmarksAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  <NuxDialogUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <NuxDialogUi.Handle />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Introducing saved posts AKA bookmarks`)}
      style={NuxDialogUi.headerMaxWidth()}
      contentContainerStyle={NuxDialogUi.noPadding()}
    >
      <Bindings.NativeView style={NuxDialogUi.marketingHeader()}>
        <Bindings.ExpoLinearGradient.Background
          colors={[RescriptUi.primary25(t.palette), t.palette.primary_100]}
          locations={[0., 1.]}
          start={{x: 0., y: 0.}}
          end={{x: 0., y: 1.}}
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        />
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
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
        <Bindings.NativeView style={NuxDialogUi.previewContainer()}>
          <Bindings.NativeView
            style={NuxDialogUi.previewFrame(
              333. /. 104.,
              NuxDialogUi.isWeb
                ? NuxDialogUi.webShadow(
                    ColorGeneration.transparentifyColor(RescriptUi.black(t.palette), 0.2),
                  )
                : NuxDialogUi.nativeShadow(t, None),
            )}
          >
            <Bindings.ExpoImage.AccessibleAsset
              accessibilityIgnoresInvertColors=true
              source={Bindings.ExpoImage.requireAsset(
                "../../../../assets/images/bookmarks_announcement_nux.webp",
              )}
              style={NuxDialogUi.previewAssetStyle(333. /. 104.)}
              alt={l(
                Lingui.msg({
                  message: `A screenshot of a post with a new button next to the share button that allows you to save the post to your bookmarks. The post is from @jcsalterego.bsky.social and reads "inventing a saturday that immediately follows monday".`,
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
            {Lingui.trans(Lingui.msg({message: "Saved Posts"}))}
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
                message: "Finally! Keep track of posts that matter to you. Save them to revisit anytime.",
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
