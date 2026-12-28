module Style = NativeStyle
module Ui = RescriptUi

module Inner = {
  @react.component
  let make = (~href: option<string>=?) => {
    let control = DialogContext.useDialogContext()
    let {translate} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let setInAppBrowser = InAppBrowser.useSetInAppBrowser()
    let openLink = UseOpenLink.useOpenLink(None)
    let onUseIAB = React.useCallback4((_: NativeEvents.gestureResponderEvent) => {
      control.close(
        Some(
          () => {
            setInAppBrowser(Some(true))
            switch href {
            | Some(href) if href !== "" => UseOpenLink.openWithOverride(openLink, href, true)
            | _ => ()
            }
          },
        ),
      )
    }, (control, setInAppBrowser, href, openLink))
    let onUseLinking = React.useCallback4((_: NativeEvents.gestureResponderEvent) => {
      control.close(
        Some(
          () => {
            setInAppBrowser(Some(false))
            switch href {
            | Some(href) if href !== "" => UseOpenLink.openWithOverride(openLink, href, false)
            | _ => ()
            }
          },
        ),
      )
    }, (control, setInAppBrowser, href, openLink))
    let onCancel = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => DialogContentTypes.closeContext(control),
      [control],
    )
    <Dialog.ScrollableInnerView label={translate(Lingui.msgTag`How should we open this link?`)}>
      <NativeView style={Style.Array([Ui.gap2xl])}>
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Typography style={Style.Array([Ui.fontBold, Ui.text2xl])}>
            {React.string(translate(Lingui.msgTag`How should we open this link?`))}
          </Typography>
          <Typography
            style={Style.Array([
              Style.Object(theme.atoms.text_contrast_high),
              Ui.leadingSnug,
              Ui.textMd,
            ])}
          >
            {React.string(
              translate(
                Lingui.msgTag`Your choice will be remembered for future links. You can change it at any time in settings.`,
              ),
            )}
          </Typography>
        </NativeView>
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Button
            label={translate(Lingui.msgTag`Use in-app browser`)}
            onPress=onUseIAB
            size=#large
            variant=#solid
            color=#primary
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Use in-app browser`))}</Button.Text>
          </Button>
          <Button
            label={translate(Lingui.msgTag`Use my default browser`)}
            onPress=onUseLinking
            size=#large
            variant=#solid
            color=#secondary
          >
            <Button.Text>
              {React.string(translate(Lingui.msgTag`Use my default browser`))}
            </Button.Text>
            <Button.Icon
              position=#right
              icon={SvgIconSquareArrowTopRight.\"SquareArrowTopRight_Stroke2_Corner0_Rounded"}
            />
          </Button>
          <Button
            label={translate(Lingui.msgTag`Cancel`)}
            onPress=onCancel
            size=#large
            variant=#ghost
            color=#secondary
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Cancel`))}</Button.Text>
          </Button>
        </NativeView>
      </NativeView>
    </Dialog.ScrollableInnerView>
  }
}

@react.component
let make = () => {
  let {inAppBrowserConsentControl} = GlobalDialogControls.useGlobalDialogsControlContext()
  if AppEnv.isWeb {
    React.null
  } else {
    <Dialog.OuterView
      control=inAppBrowserConsentControl.control
      nativeOptions={{preventExpansion: true}}
      onClose=inAppBrowserConsentControl.clear
    >
      <Dialog.HandleView />
      <Inner href=?inAppBrowserConsentControl.value />
    </Dialog.OuterView>
  }
}

let \"InAppBrowserConsentDialog" = make
