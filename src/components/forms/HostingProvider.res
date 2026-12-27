module Style = NativeStyle

type props = {
  serviceUrl: string,
  onSelectServiceUrl: string => unit,
  onOpenDialog?: unit => unit,
  minimal?: bool,
}

module MinimalButton = {
  type props = {
    label: string,
    accessibilityHint: string,
    onPress: unit => unit,
    variant: [#ghost],
    color: [#secondary],
    size: [#tiny],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module FullButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    variant: [#solid],
    color: [#secondary],
    style: Style.t,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.componentWithProps
let make = ({serviceUrl, onSelectServiceUrl, ?onOpenDialog, ?minimal}: props) => {
  let serverInputControl = BadgeUi.useDialogControl()
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let onPressSelectService = React.useCallback2(() => {
    NativeApi.Keyboard.dismiss()
    BadgeUi.openDialog(serverInputControl)
    onOpenDialog->Option.forEach(callback => callback()->ignore)
  }, (onOpenDialog, serverInputControl))
  let domain = UrlHelpers.toNiceDomain(serviceUrl)
  <>
    <ServerInput control=serverInputControl onSelect=onSelectServiceUrl />
    {minimal->Option.getOr(false)
      ? <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.flexWrap,
            RescriptUi.gapXs,
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {Lingui.trans(Lingui.msgTag`You are creating an account on`)}
          </RescriptUi.Text>
          <MinimalButton
            label=domain
            accessibilityHint={l(Lingui.msgTag`Changes hosting provider`)}
            onPress=onPressSelectService
            variant=#ghost
            color=#secondary
            size=#tiny
            style={Style.Array([
              RescriptUi.pxXs,
              Style.Object(dict{"marginHorizontal": JsValue.toUnknown(RescriptUi.spaceXs * -1.0)}),
              Style.Object(dict{"paddingVertical": JsValue.toUnknown(0)}),
            ])}
          >
            <BadgeUi.StyledButtonText style={Style.Array([RescriptUi.textSm])}>
              {React.string(domain)}
            </BadgeUi.StyledButtonText>
            <BadgeUi.SizedButtonIcon icon=SvgIconPencil.\"PencilLine_Stroke2_Corner0_Rounded" />
          </MinimalButton>
        </NativeView>
      : <FullButton
          testID="selectServiceButton"
          label=domain
          accessibilityHint={l(Lingui.msgTag`Changes hosting provider`)}
          variant=#solid
          color=#secondary
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.roundedSm,
            RescriptUi.pySm,
            RescriptUi.plMd,
            RescriptUi.prSm,
            RescriptUi.gapXs,
          ])}
          onPress=onPressSelectService
        >
          {({hovered, pressed}) => {
            let interacted = hovered || pressed
            let color = interacted
              ? RescriptUi.contrast800(theme.palette)
              : RescriptUi.contrast500(theme.palette)
            <>
              <NativeView style=RescriptUi.prXs>
                {React.jsx(
                  SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
                  dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(color)},
                )}
              </NativeView>
              <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
                {React.string(domain)}
              </RescriptUi.Text>
              <NativeView
                style={Style.Array([
                  RescriptUi.roundedSm,
                  Style.Object(
                    interacted
                      ? RescriptUi.bgContrast300(theme.atoms)
                      : theme.atoms.bg_contrast_100,
                  ),
                  Style.Object(
                    dict{"marginLeft": JsValue.toUnknown("auto"), "padding": JsValue.toUnknown(6)},
                  ),
                ])}
              >
                {React.jsx(
                  SvgIconPencil.\"PencilLine_Stroke2_Corner0_Rounded",
                  dict{
                    "size": JsValue.toUnknown("sm"),
                    "style": JsValue.toUnknown(dict{"color": JsValue.toUnknown(color)}),
                  },
                )}
              </NativeView>
            </>
          }}
        </FullButton>}
  </>
}

let \"HostingProvider" = make
