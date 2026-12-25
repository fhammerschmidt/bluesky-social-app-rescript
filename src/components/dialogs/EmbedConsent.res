module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type props = {control: BadgeUi.dialogControl, source: EmbedPlayer.source, onAccept: unit => unit}
@get external closeCallback: BadgeUi.dialogControl => unit => unit = "close"
@get_index external sourceLabel: (EmbedPlayer.labels, EmbedPlayer.source) => string = ""

module DialogHandle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module DialogClose = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module Info = {
  type props = {@as("type") kind: [#info], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

let make = React.component(({control, source, onAccept}: props) => {
  let l = Lingui.useLingui().translate
  let setExternalEmbedPref = ExternalMediaPrefs.useSetExternalEmbedPref()
  let onShowAllPress = React.useCallback3(() => {
    for key of EmbedPlayer.embedPlayerSources {
      setExternalEmbedPref(key, #show)
    }
    onAccept()
    BadgeUi.close(control)
  }, (control, onAccept, setExternalEmbedPref))
  let onShowPress = React.useCallback4(() => {
    setExternalEmbedPref(source, #show)
    onAccept()
    BadgeUi.close(control)
  }, (control, onAccept, setExternalEmbedPref, source))
  let onHidePress = React.useCallback3(() => {
    setExternalEmbedPref(source, #hide)
    BadgeUi.close(control)
  }, (control, setExternalEmbedPref, source))
  let onAccessibilityEscape = closeCallback(control)
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <DialogHandle />
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`External Media`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)}))}
    >
      <Bindings.NativeView style=RescriptUi.gapSm>
        <RescriptUi.Text style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold])}>
          {Lingui.trans(Lingui.msgTag`External Media`)}
        </RescriptUi.Text>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.mtSm, RescriptUi.mb2xl, RescriptUi.gapLg])}
        >
          <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
            {Lingui.trans(
              Lingui.msgTag`This content is hosted by ${Lingui.Text(
                sourceLabel(EmbedPlayer.externalEmbedLabels, source),
              )}. Do you want to enable external media?`,
            )}
          </RescriptUi.Text>
          <Info kind=#info>
            {Lingui.trans(
              Lingui.msgTag`External media may allow websites to collect information about you and your device. No information is sent or requested until you press the "play" button.`,
            )}
          </Info>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <Bindings.NativeView style=RescriptUi.gapMd>
        <BadgeUi.DialogButton
          label={l(Lingui.msgTag`Enable external media`)}
          onPress=onShowAllPress
          onAccessibilityEscape
          color=#primary
          size=#large
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Enable external media`)}
          </BadgeUi.ButtonText>
        </BadgeUi.DialogButton>
        <BadgeUi.DialogButton
          label={l(Lingui.msgTag`Enable this source only`)}
          onPress=onShowPress
          onAccessibilityEscape
          color=#secondary
          size=#large
        >
          <BadgeUi.ButtonText>
            {Lingui.trans(
              Lingui.msgTag`Enable ${Lingui.Text(
                sourceLabel(EmbedPlayer.externalEmbedLabels, source),
              )} only`,
            )}
          </BadgeUi.ButtonText>
        </BadgeUi.DialogButton>
        <BadgeUi.DialogButton
          label={l(Lingui.msgTag`No thanks`)}
          onAccessibilityEscape
          onPress=onHidePress
          color=#secondary
          size=#large
          variant=#ghost
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`No thanks`)}</BadgeUi.ButtonText>
        </BadgeUi.DialogButton>
      </Bindings.NativeView>
      <DialogClose />
    </BadgeUi.DialogScrollableInner>
  </BadgeUi.DialogOuter>
})

let \"EmbedConsentDialog" = make
