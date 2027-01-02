module Style = NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e &&
  NuxUtils.isExistingUserAsOf(
    "2026-12-17T00:00:00.000Z",
    ProfileModeration.createdAt(props.currentProfile),
  ) &&
  switch EditPostUtil.getAccountEditEligibility(
    ProfileModeration.createdAt(props.currentProfile)->Nullable.toOption,
    None,
  ) {
  | EditPostUtil.Eligible(_) => true
  | TooNew(_) => false
  }
)

let \"EditPostsAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {translate: l} = Lingui.useLingui()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  <NuxDialogUi.Outer
    control onClose={() => nuxDialogs.dismissActiveNux()} nativeOptions={{preventExpansion: true}}
  >
    <NuxDialogUi.Handle fill=NuxDialogUi.lightContrast200 />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Introducing post editing`)}
      style={NuxDialogUi.headerMaxWidth()}
      contentContainerStyle={Style.Array([RescriptUi.pt0, RescriptUi.px0])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.overflowHidden,
          RescriptUi.web(NuxDialogUi.headerRounded()),
        ])}
      >
        <ExpoImage.AccessibleAsset
          accessibilityIgnoresInvertColors=true
          source={ExpoImage.requireAsset(
            "../../../../assets/images/edit_posts_announcement_nux.webp",
          )}
          style={Style.Array([
            RescriptUi.wFull,
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(1508. /. 880.)}),
          ])}
          alt={l(
            Lingui.msgTag`Two hands holding a printed post. One hand crosses out a line of the post with a red pencil and writes a new line below it.`,
          )}
          useAppleWebpCodec=true
        />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.px2xl, RescriptUi.pt2xl, RescriptUi.gap4xl])}>
        <NativeView style={Style.Array([RescriptUi.gapSm])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.text4xl,
              RescriptUi.leadingTight,
              RescriptUi.fontBold,
              RescriptUi.textCenter,
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Edit Posts"}))}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug, RescriptUi.textCenter])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: "Typo? Second thoughts? Fix it without deleting and starting over.",
              }),
            )}
          </RescriptUi.Text>
        </NativeView>
        <NuxDialogUi.Button
          label={l(Lingui.msgTag`Close`)}
          size=#large
          color=#primary
          onPress={() => BadgeUi.close(control)}
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Finally", context: "edit posts announcement"}))}
          </BadgeUi.ButtonText>
        </NuxDialogUi.Button>
      </NativeView>
      <NuxDialogUi.Close />
    </NuxDialogUi.ScrollableInner>
  </NuxDialogUi.Outer>
})

let make = \"EditPostsAnnouncement"
