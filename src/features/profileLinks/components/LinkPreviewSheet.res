module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type onOpen = (ProfileLinkTypes.profileLink, RescriptUi.gestureEvent) => unit

type innerProps = {
  link: ProfileLinkTypes.profileLink,
  onOpen: onOpen,
  onReport: option<unit => unit>,
}

let sheetInner = React.component(({link, onOpen, onReport}: innerProps) => {
  let control = AfterReportUi.useDialogContext()
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let copy = async () => {
    let _ = await Bindings.ExpoClipboard.setStringAsync(link.url)
    control->BadgeUi.closeThen(() =>
      DmMessageActionUi.toastWithOptions(l(Lingui.msgTag`Link copied`), {kind: #success})
    )
  }
  <BadgeUi.DialogScrollableInner
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400.)}))}
    label={l(Lingui.msgTag`Link details`)}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapLg])}>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.pxMd,
          RescriptUi.roundedSm,
          RescriptUi.border,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(t.atoms.border_contrast_low),
          Style.Object(dict{"paddingVertical": Bindings.JsValue.toUnknown(10.)}),
        ])}
      >
        <LinkDestination url={link.url} />
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <ProfileLinkDialogUi.PreviewButton
          testID="profileLinkPreviewOpenBtn"
          label={l(Lingui.msgTag`Open link`)}
          accessibilityHint={l(Lingui.msgTag`Opens ${Lingui.Text(link.url)} outside Bluesky`)}
          onPress={e => control->BadgeUi.closeThen(() => onOpen(link, e))}
          size=#large
          color=#primary
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Open link`)}</BadgeUi.ButtonText>
          <LanguagePickerUi.ButtonIcon icon=SvgIconArrow.\"ArrowTopRight_Stroke2_Corner0_Rounded" />
        </ProfileLinkDialogUi.PreviewButton>
        <ProfileLinkDialogUi.PreviewButton
          testID="profileLinkPreviewCopyBtn"
          label={l(Lingui.msgTag`Copy link`)}
          onPress={_ => copy()->ignore}
          size=#large
          color=#secondary
        >
          <LanguagePickerUi.ButtonIcon icon=SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded" />
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Copy link`)}</BadgeUi.ButtonText>
        </ProfileLinkDialogUi.PreviewButton>
        {switch onReport {
        | Some(onReport) if Bindings.JsValue.isTruthy(onReport) =>
          <ProfileLinkDialogUi.PreviewButton
            testID="profileLinkPreviewReportBtn"
            label={l(Lingui.msgTag`Report link`)}
            onPress={_ => control->BadgeUi.closeThen(onReport)}
            size=#large
            color=#negative_subtle
          >
            <LanguagePickerUi.ButtonIcon icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded" />
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Report link`)}</BadgeUi.ButtonText>
          </ProfileLinkDialogUi.PreviewButton>
        | _ => React.null
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
})

type props = {
  control: BadgeUi.dialogControl,
  link: Null.t<ProfileLinkTypes.profileLink>,
  onOpen: onOpen,
  onReport?: unit => unit,
}

let make = React.component(({control, link, onOpen, ?onReport}: props) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {switch link {
    | Null.Value(link) => React.jsx(sheetInner, {link, onOpen, onReport})
    | Null => React.null
    }}
  </BadgeUi.DialogOuter>
)

let \"LinkPreviewSheet" = make
