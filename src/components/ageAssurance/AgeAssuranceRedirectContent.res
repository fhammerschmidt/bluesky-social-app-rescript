module Style = NativeStyle

type surface = Dialog | Overlay

@react.component
let make = (~surface, ~phase: AgeAssuranceRedirectCore.phase, ~onClose) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let overlay = surface === Overlay
  let title = switch phase {
  | Succeeded => Lingui.trans(Lingui.msgTag`Success`)
  | ConnectionIssue => Lingui.trans(Lingui.msgTag`Connection issue`)
  | Verifying => Lingui.trans(Lingui.msgTag`Verifying`)
  }
  let body = switch phase {
  | Succeeded =>
    Lingui.trans(
      Lingui.msgTag`We've confirmed your age assurance status. You can now close this dialog.`,
    )
  | ConnectionIssue =>
    Lingui.trans(
      Lingui.msgTag`We were unable to receive the verification due to a connection issue. It may arrive later. If it does, your account will update automatically.`,
    )
  | Verifying =>
    Lingui.trans(
      Lingui.msgTag`We're confirming your age assurance status with our servers. This should only take a few seconds.`,
    )
  }
  <>
    <NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.wFull])}>
      <AgeAssuranceBadge />
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.justifyBetween,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.ptLg,
          RescriptUi.pbMd,
        ])}
      >
        {switch phase {
        | Succeeded =>
          React.jsx(
            SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("sm"),
              "fill": JsValue.toUnknown(RescriptUi.positive500(theme.palette)),
            },
          )
        | ConnectionIssue =>
          React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown(overlay ? "lg" : "md"),
              "fill": JsValue.toUnknown(RescriptUi.negative500(theme.palette)),
            },
          )
        | Verifying => React.null
        }}
        <RescriptUi.Text
          style={Style.Array([
            overlay ? RescriptUi.text3Xl : RescriptUi.textXl,
            RescriptUi.fontBold,
          ])}
        >
          {title}
        </RescriptUi.Text>
        {phase === Verifying
          ? <AgeAssuranceRedirectUi.Loader size={overlay ? #lg : #md} />
          : React.null}
      </NativeView>
      <RescriptUi.Text
        style={overlay && phase !== Succeeded
          ? Style.Array([
              RescriptUi.textMd,
              Style.Object(theme.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
            ])
          : Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
      >
        {body}
      </RescriptUi.Text>
      {phase !== Verifying && (overlay || AppEnv.isNative)
        ? <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.ptLg])}>
            <AgeAssuranceDialogUi.Button
              label={translate(Lingui.msgTag`Close`)}
              size=#large
              variant=#solid
              color=#secondary
              onPress=onClose
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close`)}</BadgeUi.ButtonText>
            </AgeAssuranceDialogUi.Button>
          </NativeView>
        : React.null}
    </NativeView>
    {surface === Dialog && phase !== Verifying ? <ModerationDialogUi.Close /> : React.null}
  </>
}
