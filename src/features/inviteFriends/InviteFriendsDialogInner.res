module Style = NativeStyle
module Ui = RescriptUi

type props = {control: DialogTypes.control}
type logDetails = {safeMessage: JsPromise.reason}
type phase = Loading | Failed | Ready(string)

let logError = (message, reason) =>
  Logger.logger.error(LoggerTypes.Text(message), Some(({safeMessage: reason}: logDetails)))

let minHeight = Style.Object(dict{"minHeight": JsValue.toUnknown(360)})

module LoadingView = {
  @react.component
  let make = () =>
    <NativeView style={Style.Array([Ui.alignCenter, Ui.justifyCenter, minHeight])}>
      {React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xl")})}
    </NativeView>
}

@react.componentWithProps
let make = ({control}: props) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let analytics = Analytics.useAnalytics()
  let navigation = ReactNavigation.useNavigation()
  let {currentAccount} = SessionContexts.useSession()
  let profileQuery = ProfileQueries.useProfileQuery({
    did: currentAccount->Option.map(account => account.did),
  })
  let (themeKey, setThemeKey) = UseInviteThemeKey.useInviteThemeKey()
  let captureRef: React.ref<Nullable.t<ViewShot.instance>> = React.useRef(Nullable.null)
  let inviteTheme = Themes.getInviteTheme(themeKey)
  let variant = theme.name == #light ? inviteTheme.light : inviteTheme.dark
  let profile = profileQuery->ReactQuery.fullData
  // The AT Protocol sentinel represents an unresolvable DID, not a shareable handle.
  let handle =
    profile
    ->Option.map(ProfileModeration.handle)
    ->Option.filter(handle => handle != "" && handle != "handle.invalid")
  let avatarUri =
    profile->Option.flatMap(profile => ProfileModeration.avatar(profile)->Nullable.toOption)
  let canonicalShareUrl = handle->Option.map(InviteFriendsUrls.getInviteShareUrl)->Option.getOr("")
  let displayUrl = handle->Option.map(InviteFriendsUrls.getInviteDisplayUrl)->Option.getOr("")
  let phase = if profileQuery->ReactQuery.fullLoadingObserved {
    Loading
  } else if profileQuery->ReactQuery.fullRawError->JsValue.isTruthy {
    Failed
  } else {
    switch handle {
    | Some(handle) => Ready(handle)
    | None => Failed
    }
  }
  let onShare = async () =>
    if canonicalShareUrl == "" {
      Toast.showText(translate(Lingui.msgTag`Could not share – please try again`), {kind: #error})
    } else {
      Analytics.metricEvent(
        analytics :> Analytics.baseContext,
        MetricEvent.inviteActionShare,
        {},
        None,
      )
      await NativeControl.createAwaitGuard(
        () => Sharing.shareUrl(canonicalShareUrl),
        () => (),
        logError("InviteFriendsDialog: share failed", _),
      )()
    }
  let onDownload = async () => {
    if AppEnv.isNative {
      if canonicalShareUrl == "" {
        Toast.showText(
          translate(Lingui.msgTag`Could not download – please try again`),
          {kind: #error},
        )
      } else {
        let captured = switch captureRef.current->Nullable.toOption {
        | Some(instance) =>
          instance
          ->ViewShot.captureMethod
          ->Option.map(capture => ViewShot.callCapture(capture, instance, []))
        | None => None
        }
        let uri = switch captured {
        | Some(pending) => Some(await pending)
        | None => await Promise.resolve(None)
        }
        switch uri {
        | Some(uri) if uri != "" =>
          // Saving requires add-only access, not reading the person's library.
          let permission = await MediaLibrary.requestPermissionsAsync(Some(true), None)
          if permission.granted {
            await NativeControl.createAwaitGuard(
              () => MediaLibrary.\"Asset".create(`file://${uri}`, None),
              () => {
                Analytics.metricEvent(
                  analytics :> Analytics.baseContext,
                  MetricEvent.inviteActionDownload,
                  {},
                  None,
                )
                Toast.show(
                  React.string(translate(Lingui.msgTag`QR code saved to your camera roll!`)),
                  None,
                )
              },
              reason => {
                logError("InviteFriendsDialog: download failed", reason)
                Toast.showText(
                  translate(Lingui.msgTag`An error occurred while saving the QR code!`),
                  {kind: #error},
                )
              },
            )()
          } else {
            Toast.showText(
              translate(
                Lingui.msgTag`You must grant access to your photo library to save a QR code`,
              ),
              {kind: #error},
            )
          }
        | _ => Toast.showText(translate(Lingui.msgTag`Could not capture QR code`), {kind: #error})
        }
      }
    }
  }
  let onScan = () => {
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.inviteActionScan,
      {},
      None,
    )
    BadgeUi.closeThen(control, () => CommonRoute.navigate(navigation, InviteScanner({params: ()})))
  }
  let onCopy = async () =>
    if canonicalShareUrl == "" {
      Toast.showText(translate(Lingui.msgTag`Could not copy – please try again`), {kind: #error})
    } else {
      await NativeControl.createAwaitGuard(
        () => ExpoClipboard.setStringAsync(canonicalShareUrl),
        () => {
          Analytics.metricEvent(
            analytics :> Analytics.baseContext,
            MetricEvent.inviteActionCopy,
            {},
            None,
          )
          Toast.show(React.string(translate(Lingui.msgTag`Profile link copied`)), None)
        },
        reason => {
          logError("InviteFriendsDialog: copy failed", reason)
          Toast.showText(translate(Lingui.msgTag`Failed to copy link`), {kind: #error})
        },
      )()
    }
  let onThemeChange = (next: Themes.key) => {
    Analytics.metricEvent(
      analytics :> Analytics.baseContext,
      MetricEvent.inviteThemeChange,
      {themeKey: next},
      None,
    )
    setThemeKey(Some(next))
  }

  <Dialog.ScrollableInnerView
    label={translate(Lingui.msgTag`Share Profile`)}
    contentContainerStyle={Style.Array([Ui.pt0, Ui.px0])}
    header={<Dialog.HeaderView
      renderLeft={() =>
        <Button
          label={translate(Lingui.msgTag`Done`)}
          onPress={_ => DialogTypes.closeControl(control)}
          size=#small
          color=#primary
          variant=#ghost
          style={Style.Array([Ui.roundedFull])}
        >
          <Button.Text style={Style.Array([Ui.textMd])}>
            {React.string(translate(Lingui.msgTag`Done`))}
          </Button.Text>
        </Button>}
    >
      <Dialog.HeaderTextView>
        {React.string(translate(Lingui.msgTag`Share Profile`))}
      </Dialog.HeaderTextView>
    </Dialog.HeaderView>}
  >
    <NativeView style={Style.Array([Ui.alignCenter, Ui.ptXl, Ui.pxXl])}>
      <ThemePicker value=themeKey onChange=onThemeChange />
      <NativeView style={Style.Array([Ui.mt5xl])}>
        {switch phase {
        | Loading => <LoadingView />
        | Failed =>
          <NativeView style={Style.Array([Ui.wFull, minHeight])}>
            <Error
              title={translate(Lingui.msgTag`Could not load profile`)}
              message={translate(Lingui.msgTag`Try again in a moment.`)}
              onRetry={profileQuery->ReactQuery.fullRefetch}
              hideBackButton=true
            />
          </NativeView>
        | Ready(handle) =>
          <React.Suspense fallback={<LoadingView />}>
            <ThemedQrCard
              variant
              shareUrl=canonicalShareUrl
              handle
              ?avatarUri
              captureRef={ReactRef.Object(captureRef)}
            />
          </React.Suspense>
        }}
      </NativeView>
      <NativeView
        style={Style.Array([Ui.wFull, Style.Object(dict{"marginTop": JsValue.toUnknown(48)})])}
      >
        <ActionButtons
          onShare={() => onShare()->ignore} onDownload={() => onDownload()->ignore} onScan
        />
      </NativeView>
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.justifyCenter,
          Ui.wFull,
          Ui.mt4xl,
          Style.Object(dict{"gap": JsValue.toUnknown(24)}),
        ])}
      >
        <Divider style={Style.Array([Ui.flex1])} />
        <Ui.Text style={Style.Array([Ui.textSm, Style.Object(theme.atoms.text_contrast_medium)])}>
          {React.string(
            translate(
              Lingui.msg({
                message: "Invite link",
                context: "profile invite",
                comment: "Link that invites someone to follow your profile, distinct from a group chat invite link",
              }),
            ),
          )}
        </Ui.Text>
        <Divider style={Style.Array([Ui.flex1])} />
      </NativeView>
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.wFull,
          Ui.mt4xl,
          Style.Object(
            dict{
              "height": JsValue.toUnknown(44),
              "gap": JsValue.toUnknown(4),
              "paddingHorizontal": JsValue.toUnknown(12),
              "paddingVertical": JsValue.toUnknown(11),
              "borderRadius": JsValue.toUnknown(10),
              "backgroundColor": JsValue.toUnknown(theme.palette.contrast_50),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(20),
            "height": JsValue.toUnknown(20),
            "fill": JsValue.toUnknown(Ui.color(theme.atoms.text_contrast_medium)),
          },
        )}
        <Ui.Text
          style={Style.Array([
            Ui.flex1,
            Ui.textMd,
            Style.Object(
              dict{
                "color": JsValue.toUnknown(theme.palette.contrast_975),
                "lineHeight": JsValue.toUnknown(19.5),
              },
            ),
          ])}
          numberOfLines=1.
        >
          {React.string(displayUrl == "" ? " " : displayUrl)}
        </Ui.Text>
        <NativePressable.Pressed
          accessibilityRole=#button
          accessibilityLabel={translate(Lingui.msgTag`Copy invite link`)}
          accessibilityHint={translate(
            Lingui.msgTag`Copies the canonical profile URL to the clipboard`,
          )}
          onPress={() => onCopy()->ignore}
          hitSlop=8.
          style={({pressed}) => Style.Array([
            Style.Object(dict{"opacity": JsValue.toUnknown(pressed ? 0.7 : 1.)}),
          ])}
        >
          <Ui.Text
            style={Style.Array([
              Ui.textMd,
              Ui.fontSemiBold,
              Style.Object(
                dict{
                  "color": JsValue.toUnknown(theme.palette.primary_500),
                  "lineHeight": JsValue.toUnknown(19.5),
                },
              ),
            ])}
          >
            {React.string(translate(Lingui.msgTag`Copy`))}
          </Ui.Text>
        </NativePressable.Pressed>
      </NativeView>
    </NativeView>
  </Dialog.ScrollableInnerView>
}

let \"InviteFriendsDialogInner" = make
