module Style = NativeStyle
module Ui = RescriptUi

type warning = GlobalDialogControls.linkWarning

module LinkBox = {
  @react.component
  let make = (~href: string) => {
    let theme = Ui.useTheme()
    let tlds = UseTLDs.useTLDs()
    let (scheme, hostname, rest) = React.useMemo2(() => {
      try {
        let parsed = Url.make(href)
        // Until the lazy suffix list loads, emphasize the whole hostname.
        let (subdomain, apexDomain) = switch tlds {
        | Some(tlds) => UrlHelpers.splitApexDomain(Url.hostname(parsed), tlds)
        | None => ("", Url.hostname(parsed))
        }
        (
          Url.protocol(parsed) ++ "//" ++ subdomain,
          apexDomain,
          Url.pathname(parsed)->String.replaceRegExp(/\/$/, "") ++
          Url.search(parsed) ++
          Url.hash(parsed),
        )
      } catch {
      | _ => ("", href, "")
      }
    }, (href, tlds))
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_medium),
        Ui.pxMd,
        Style.Object(dict{"paddingVertical": JsValue.toUnknown(10.)}),
        Ui.roundedSm,
        Ui.border,
      ])}
    >
      <Typography
        style={Style.Array([
          Ui.textMd,
          Ui.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {React.string(scheme)}
        <Typography
          style={Style.Array([
            Ui.textMd,
            Ui.leadingSnug,
            Style.Object(theme.atoms.text),
            Ui.fontSemiBold,
          ])}
        >
          {React.string(hostname)}
        </Typography>
        {React.string(rest)}
      </Typography>
    </NativeView>
  }
}

module Inner = {
  @react.component
  let make = (~link: option<warning>=?) => {
    let control = DialogContext.useDialogContext()
    let {translate} = Lingui.useLingui()
    let theme = Ui.useTheme()
    let openLink = UseOpenLink.useOpenLink(None)
    let {gtMobile} = Ui.useBreakpoints()
    let potentiallyMisleading = React.useMemo1(
      () => link->Option.mapOr(false, link => UrlHelpers.isPossiblyAUrl(link.displayText)),
      [link],
    )
    let onPressVisit = React.useCallback3((_: NativeEvents.gestureResponderEvent) => {
      control.close(
        Some(
          () =>
            switch link {
            | Some(link) =>
              if link.share->Option.getOr(false) {
                Sharing.shareUrl(link.href)->ignore
              } else {
                openLink(link.href, None, Some(true))
              }
            | None => ()
            },
        ),
      )
    }, (control, link, openLink))
    let onCancel = React.useCallback1(
      (_: NativeEvents.gestureResponderEvent) => DialogContentTypes.closeContext(control),
      [control],
    )
    let sharing = link->Option.mapOr(false, link => link.share->Option.getOr(false))
    let visitLabel = sharing
      ? translate(Lingui.msgTag`Share link`)
      : translate(Lingui.msgTag`Visit site`)
    <Dialog.ScrollableInnerView
      style=?{Style.optionalProp(Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(450.)})))}
      label={potentiallyMisleading
        ? translate(Lingui.msgTag`Potentially misleading link warning`)
        : translate(Lingui.msgTag`Leaving Bluesky`)}
    >
      <NativeView style={Style.Array([Ui.gap2xl])}>
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Typography style={Style.Array([Ui.fontBold, Ui.text2xl])}>
            {React.string(
              potentiallyMisleading
                ? translate(Lingui.msgTag`Potentially misleading link`)
                : translate(Lingui.msgTag`Leaving Bluesky`),
            )}
          </Typography>
          <Typography
            style={Style.Array([
              Style.Object(theme.atoms.text_contrast_high),
              Ui.textMd,
              Ui.leadingSnug,
            ])}
          >
            {React.string(
              translate(Lingui.msgTag`This link is taking you to the following website:`),
            )}
          </Typography>
          {switch link {
          | Some(link) => <LinkBox href=link.href />
          | None => React.null
          }}
          {potentiallyMisleading
            ? <Typography
                style={Style.Array([
                  Style.Object(theme.atoms.text_contrast_high),
                  Ui.textMd,
                  Ui.leadingSnug,
                ])}
              >
                {React.string(translate(Lingui.msgTag`Make sure this is where you intend to go!`))}
              </Typography>
            : React.null}
        </NativeView>
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Ui.gapSm,
            gtMobile ? Style.Array([Ui.flexRowReverse, Ui.justifyStart]) : Style.False,
          ])}
        >
          <Button
            label=visitLabel
            accessibilityHint={translate(
              Lingui.msgTag`Opens link ${Lingui.Text(link->Option.mapOr("", link => link.href))}`,
            )}
            onPress=onPressVisit
            size=#large
            variant=#solid
            color={potentiallyMisleading ? #secondary_inverted : #primary}
          >
            <Button.Text>{React.string(visitLabel)}</Button.Text>
          </Button>
          <Button
            label={translate(Lingui.msgTag`Go back`)}
            onPress=onCancel
            size=#large
            variant=#ghost
            color=#secondary
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Go back`))}</Button.Text>
          </Button>
        </NativeView>
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

@react.component
let make = () => {
  let {linkWarningDialogControl} = GlobalDialogControls.useGlobalDialogsControlContext()
  <Dialog.OuterView
    control=linkWarningDialogControl.control
    nativeOptions={{preventExpansion: true}}
    webOptions={{alignCenter: true}}
    onClose=linkWarningDialogControl.clear
  >
    <Dialog.HandleView />
    <Inner link=?linkWarningDialogControl.value />
  </Dialog.OuterView>
}

let \"LinkWarningDialog" = make

module Custom = {
  type props = {control: DialogTypes.control, link?: warning}

  @react.componentWithProps
  let make = ({control, ?link}: props) =>
    <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
      <Dialog.HandleView />
      <Inner ?link />
    </Dialog.OuterView>
}

let \"CustomLinkWarningDialog" = Custom.make
