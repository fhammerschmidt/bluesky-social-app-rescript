module Style = NativeStyle
module Lingui = Bindings.Lingui

let enabled = NuxUtils.createIsEnabledCheck((props: NuxDialogUi.enabledProps) =>
  !NuxDialogUi.isE2e &&
  AppEnv.isNative &&
  NuxUtils.isExistingUserAsOf(
    "2025-12-16T00:00:00.000Z",
    ProfileModeration.createdAt(props.currentProfile),
  ) &&
  CountryAllowlist.isFindContactsFeatureEnabled(props.geolocation.countryCode)
)

let \"FindContactsAnnouncement" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let nuxDialogs = NuxDialogUi.useNuxDialogContext()
  let control = BadgeUi.useDialogControl()
  NuxDialogUi.useAutoOpen(control)
  let onClose = React.useCallback1(() => nuxDialogs.dismissActiveNux(), [nuxDialogs])
  <NuxDialogUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <NuxDialogUi.Handle />
    <NuxDialogUi.ScrollableInner
      label={l(Lingui.msgTag`Introducing finding friends via contacts`)}
      style={NuxDialogUi.headerMaxWidth()}
      contentContainerStyle={NuxDialogUi.noPadding()}
    >
      <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.pt3xl])}>
        <ExpoLinearGradient.Background
          colors={[RescriptUi.primary200(t.palette), RescriptUi.backgroundColor(t.atoms.bg)]}
          locations={[0., 1.]}
          start={{x: 0., y: 0.}}
          end={{x: 0., y: 1.}}
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.ptSm,
            RescriptUi.px5xl,
            RescriptUi.pb4xl,
          ])}
        >
          <ExpoImage.AccessibleAsset
            accessibilityIgnoresInvertColors=true
            source={ExpoImage.requireAsset(
              "../../../../assets/images/find_friends_illustration.webp",
            )}
            style={Style.Array([
              RescriptUi.wFull,
              Style.Object(dict{"aspectRatio": JsValue.toUnknown(1278. /. 661.)}),
            ])}
            alt={l(
              Lingui.msgTag`An illustration depicting user avatars flowing from a contact book into the Bluesky app`,
            )}
            useAppleWebpCodec=true
          />
        </NativeView>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.pxXl, RescriptUi.gap5xl])}>
        <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.alignCenter])}>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.text4xl,
              RescriptUi.leadingTight,
              RescriptUi.fontBold,
              RescriptUi.textCenter,
              NuxDialogUi.titleWidth(),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Find your friends"}))}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
              RescriptUi.textCenter,
              NuxDialogUi.descriptionWidth(),
            ])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: "Bluesky is more fun with friends! Import your contacts to see who’s already here.",
              }),
            )}
          </RescriptUi.Text>
        </NativeView>
        <NuxDialogUi.Button
          label={l(Lingui.msgTag`Import Contacts`)}
          size=#large
          color=#primary
          onPress={() => {
            PostUi.metricEvent(ax, MetricEvent.contactsNuxCtaPressed, {})
            BadgeUi.closeThen(control, () =>
              NuxDialogUi.navigate({name: #FindContactsFlow, params: None})
            )
          }}
          style={Style.Array([RescriptUi.wFull])}
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msg({message: "Import Contacts"}))}
          </BadgeUi.ButtonText>
        </NuxDialogUi.Button>
      </NativeView>
      <NuxDialogUi.Close />
    </NuxDialogUi.ScrollableInner>
  </NuxDialogUi.Outer>
})
