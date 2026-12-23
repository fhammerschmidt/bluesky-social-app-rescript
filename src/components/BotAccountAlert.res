module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {control: BadgeUi.dialogControl, profile: Bindings.ProfileModeration.view}
type navigation = {name: [#AutomationLabelSettings], params: option<unknown>}
@module("#/Navigation") external navigate: navigation => unit = "navigate"

let \"BotAccountAlert" = React.component((props: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let isSelf = BadgeUi.useIsSelf(props.profile)
  let description = isSelf
    ? l(
        Lingui.msg({
          message: "You have marked this account as automated. You can remove it at any time from your account settings.",
        }),
      )
    : l(Lingui.msg({message: "This account has been marked as automated by its owner."}))
  <BadgeUi.DialogOuter control={props.control} nativeOptions={{preventExpansion: true}}>
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msg({message: "Automated account"}))}
      style={Style.Array([Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(320.0)}))])}
    >
      <View style={Style.Array([Ui.alignCenter, Ui.pbMd, Ui.shadowSm])}>
        {React.jsx(
          SvgIconBot.\"Bot_Filled_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(48.0),
            "fill": JsValue.toUnknown(t.atoms.text_contrast_medium->Ui.color),
          },
        )}
      </View>
      <View style={Style.Array([Ui.alignCenter])}>
        <Ui.Text
          style={Style.Array([
            Ui.leadingSnug,
            Ui.textCenter,
            Ui.pbXl,
            Ui.textMd,
            Style.Object(t.atoms.text_contrast_high),
            Style.Object(dict{"maxWidth": JsValue.toUnknown(300.0)}),
          ])}
        >
          {React.string(description)}
        </Ui.Text>
      </View>
      <View style={Style.Array([Ui.wFull, Ui.gapSm])}>
        <BadgeUi.DialogButton
          label={l(Lingui.msg({message: "Okay"}))}
          onPress={() => props.control->BadgeUi.close}
          color=#primary
          size=#large
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Okay"}))}</BadgeUi.ButtonText>
        </BadgeUi.DialogButton>
        {isSelf
          ? <BadgeUi.DialogButton
              label={l(Lingui.msg({message: "Open settings"}))}
              onPress={() =>
                props.control->BadgeUi.closeThen(() =>
                  navigate({name: #AutomationLabelSettings, params: None})
                )}
              color=#secondary
              size=#large
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Open settings"}))}
              </BadgeUi.ButtonText>
            </BadgeUi.DialogButton>
          : React.null}
      </View>
    </BadgeUi.DialogScrollableInner>
  </BadgeUi.DialogOuter>
})

let make = \"BotAccountAlert"
