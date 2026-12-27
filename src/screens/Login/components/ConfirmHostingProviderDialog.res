module Style = NativeStyle

// Only the length is ever passed to this confirmation gate, never the password.
type summaryProps = {host: string, identifier: string, passwordLength: int, onConfirm: unit => unit}

type props = {
  control: BadgeUi.dialogControl,
  host: string,
  identifier: string,
  passwordLength: int,
  onConfirm: unit => unit,
}

type row = {kind: [#host | #identifier | #password], icon: TEMPLATE.icon, value: string}

module DialogInner = {
  @react.componentWithProps
  let make = ({host, identifier, passwordLength, onConfirm}: summaryProps) => {
    let control = BadgeUi.useDialogContext()
    let {translate: l} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let rows = [
      {kind: #host, icon: SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded", value: host},
      {kind: #identifier, icon: SvgIconPerson.\"Person_Stroke2_Corner0_Rounded", value: identifier},
      {
        kind: #password,
        icon: SvgIconKey.\"Key_Stroke2_Corner2_Rounded",
        value: String.repeat("•", passwordLength),
      },
    ]
    <ServerInputUi.ScrollableInner
      accessibilityDescribedBy="dialog-description"
      accessibilityLabelledBy="dialog-title"
      style={RescriptUi.web(
        Style.Array([
          Style.Object(
            dict{"maxWidth": JsValue.toUnknown(400), "borderRadius": JsValue.toUnknown(36)},
          ),
        ]),
      )}
    >
      <NativeView style={Style.Array([RescriptUi.relative, RescriptUi.gapMd, RescriptUi.wFull])}>
        <RescriptUi.Text
          nativeID="dialog-title"
          style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold, RescriptUi.pr5xl])}
        >
          {Lingui.trans(Lingui.msgTag`Everything look right?`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          nativeID="dialog-description"
          style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
        >
          {Lingui.transWithComponents(
            Lingui.msgTag`Your username and password will be shared with <0>${Lingui.Text(
              host,
            )}</0>. If you don’t recognize this provider, double-check your username.`,
            dict{
              "0": <RescriptUi.TextSlot
                style={Style.Array([
                  RescriptUi.textMd,
                  RescriptUi.leadingSnug,
                  RescriptUi.fontBold,
                ])}
              />,
            },
          )}
        </RescriptUi.Text>
        <NativeView
          style={Style.Array([
            RescriptUi.roundedMd,
            RescriptUi.border,
            Style.Object(theme.atoms.border_contrast_medium),
            RescriptUi.overflowHidden,
          ])}
        >
          {rows
          ->Array.mapWithIndex(({kind, icon, value}, index) =>
            <React.Fragment key={kind :> string}>
              {index !== 0
                ? <NativeView
                    style={Style.Array([
                      RescriptUi.borderT,
                      Style.Object(theme.atoms.border_contrast_medium),
                    ])}
                  />
                : React.null}
              <NativeView
                style={Style.Array([
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.gapSm,
                  RescriptUi.pxMd,
                  Style.Object(theme.atoms.bg_contrast_25),
                  Style.Object(dict{"paddingVertical": JsValue.toUnknown(10)}),
                ])}
              >
                {React.jsx(
                  icon,
                  dict{
                    "size": JsValue.toUnknown("sm"),
                    "style": JsValue.toUnknown(
                      Style.Array([
                        Style.Object(RescriptUi.textContrastLow(theme.atoms)),
                        RescriptUi.native(RescriptUi.mt2xs),
                      ]),
                    ),
                  },
                )}
                <RescriptUi.Text
                  numberOfLines=1.0
                  style={Style.Array([
                    Style.Object(theme.atoms.text_contrast_high),
                    RescriptUi.flex1,
                    RescriptUi.textSm,
                  ])}
                >
                  {React.string(value)}
                </RescriptUi.Text>
              </NativeView>
            </React.Fragment>
          )
          ->React.array}
        </NativeView>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`This is just a one-time security check, since we haven't seen this account on this device before.`,
          )}
        </RescriptUi.Text>
        <LoginResetUi.Button
          color=#primary
          size=#large
          onPress={() => BadgeUi.closeThen(control, () => onConfirm())}
          label={l(Lingui.msgTag`Continue`)}
          accessibilityHint={l(Lingui.msgTag`Continue signing in`)}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Continue`)}</BadgeUi.ButtonText>
        </LoginResetUi.Button>
        <LoginResetUi.Button
          color=#secondary
          size=#large
          onPress={() => BadgeUi.close(control)}
          label={l(Lingui.msgTag`Go back`)}
          accessibilityHint={l(Lingui.msgTag`Cancels signing in so you can check your username`)}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Go back`)}</BadgeUi.ButtonText>
        </LoginResetUi.Button>
      </NativeView>
      <ServerInputUi.Close />
    </ServerInputUi.ScrollableInner>
  }
}

@react.componentWithProps
let make = ({control, host, identifier, passwordLength, onConfirm}: props) =>
  <ServerInputUi.Outer control nativeOptions={{preventExpansion: true}}>
    <DateFieldUi.DialogHandle />
    <DialogInner host identifier passwordLength onConfirm />
  </ServerInputUi.Outer>

let \"ConfirmHostingProviderDialog" = make
