module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {iconStyle: Style.t, iconOffset?: float}

let \"InviteInfo" = React.component(({iconStyle, ?iconOffset}: props) => {
  let iconOffset = iconOffset->Option.getOr(0.)
  let {translate: l} = Lingui.useLingui()
  let control = BadgeUi.useDialogControl()
  let style = Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug, RescriptUi.mtXs])
  <>
    <ContactDiscoveryUi.InfoButton
      label={l(Lingui.msgTag`Learn more about how inviting friends works`)}
      onPress={ContactDiscoveryUi.openCallback(control)}
      hitSlop=RescriptUi.hitSlop20
      style={RescriptUi.android(
        Style.Object(dict{"transform": Bindings.JsValue.toUnknown([{"translateY": iconOffset}])}),
      )}
    >
      {React.jsx(
        SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
        dict{
          "style": Bindings.JsValue.toUnknown(iconStyle),
          "size": Bindings.JsValue.toUnknown("sm"),
        },
      )}
    </ContactDiscoveryUi.InfoButton>
    <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
      <GrowthbookUi.Handle />
      <ContactDiscoveryUi.ScrollableInner label={l(Lingui.msgTag`Invite Friends`)}>
        <RescriptUi.Text style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold])}>
          {Lingui.trans(Lingui.msg({message: "Invite Friends"}))}
        </RescriptUi.Text>
        <RescriptUi.Text style>
          {Lingui.trans(
            Lingui.msg({
              message: "It looks like some of your contacts have not tried to find you here yet. You can personally invite them by customizing a draft message we will provide.",
            }),
          )}
        </RescriptUi.Text>
        <RescriptUi.Text style={Style.Array([style, RescriptUi.fontMedium, RescriptUi.mtLg])}>
          {Lingui.trans(Lingui.msg({message: "How it works:"}))}
        </RescriptUi.Text>
        <RescriptUi.Text style>
          {React.string("• ")}
          {Lingui.trans(Lingui.msg({message: "Choose who to invite"}))}
        </RescriptUi.Text>
        <RescriptUi.Text style>
          {React.string("• ")}
          {Lingui.trans(Lingui.msg({message: "Personalize the message"}))}
        </RescriptUi.Text>
        <RescriptUi.Text style>
          {React.string("• ")}
          {Lingui.trans(Lingui.msg({message: "Send the message from your phone"}))}
        </RescriptUi.Text>
        <RescriptUi.Text style>
          {React.string("•")}
          {React.string(" ")}
          {Lingui.trans(
            Lingui.msg({
              message: "We don't store your friends' phone numbers or send any messages",
            }),
          )}
        </RescriptUi.Text>
        <ContactDiscoveryUi.DoneButton
          label={l(Lingui.msgTag`Done`)}
          onPress={() => BadgeUi.close(control)}
          size=#large
          color=#primary
          style={Style.Array([RescriptUi.mt2xl])}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Done"}))}</BadgeUi.ButtonText>
        </ContactDiscoveryUi.DoneButton>
      </ContactDiscoveryUi.ScrollableInner>
    </BadgeUi.DialogOuter>
  </>
})

let make = \"InviteInfo"
