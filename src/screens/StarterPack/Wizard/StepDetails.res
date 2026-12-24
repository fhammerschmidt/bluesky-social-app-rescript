module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
type props = {}

let nameLength = (state: StarterPackWizardState.state) =>
  state.name->Option.map(name => name->String.length->Int.toFloat)

@val external infinity: float = "Infinity"

let \"StepDetails" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let (state, dispatch) = StarterPackWizardState.useWizardState()
  let {currentAccount} = ListQueryContext.useSession()
  let {data: currentProfile} = StarterPackWizardUi.useProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
    staleTime: infinity,
  })
  let name = switch currentProfile {
  | Nullable.Value(profile) =>
    switch Bindings.ProfileModeration.displayName(profile) {
    | Some(name) if Bindings.JsValue.isTruthy(name) => name
    | _ => Bindings.ProfileModeration.handle(profile)
    }
  | _ => ""
  }
  <ScreenTransitionUi direction=state.transitionDirection enabledWeb=true>
    <View style={Style.Array([Ui.pxXl, Ui.gapXl, Ui.mt4xl])}>
      <View style={Style.Array([Ui.gapMd, Ui.alignCenter, Ui.pxMd, Ui.mbMd])}>
        {React.jsx(
          SvgIconBrandsStarterPack.\"StarterPackMultiPathLarge",
          dict{
            "width": Bindings.JsValue.toUnknown(90.),
            "gradient": Bindings.JsValue.toUnknown("sky"),
          },
        )}
        <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.text3Xl])}>
          {Lingui.trans(Lingui.msgTag`Invites, but personal`)}
        </Ui.Text>
        <Ui.Text style={Style.Array([Ui.textCenter, Ui.textMd, Ui.pxMd])}>
          {Lingui.trans(
            Lingui.msgTag`Invite your friends to follow your favorite feeds and people`,
          )}
        </Ui.Text>
      </View>
      <View>
        <TextFieldUi.LabelText>
          {Lingui.trans(Lingui.msgTag`What do you want to call your Starter Pack?`)}
        </TextFieldUi.LabelText>
        <TextFieldUi.Root>
          <TextFieldUi.ControlledInput
            label={Bindings.JsValue.isTruthy(name)
              ? l(Lingui.msgTag`${Lingui.Text(name)}’s Starter Pack`)
              : l(Lingui.msgTag`My Starter Pack`)}
            value=state.name
            onChangeText={text => dispatch(SetName({name: text}))}
          />
          <TextFieldUi.SuffixText
            label={l(
              Lingui.msg({
                comment: "Accessibility label describing how many characters the user has entered out of a 50-character limit in a text input field",
                message: Lingui.optionalNumericMacroTemplate`${nameLength(state)} out of 50`,
              }),
            )}
          >
            <Ui.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
              {React.array([
                React.float(nameLength(state)->Option.getOr(0.0)),
                React.string("/50"),
              ])}
            </Ui.Text>
          </TextFieldUi.SuffixText>
        </TextFieldUi.Root>
      </View>
      <View>
        <TextFieldUi.LabelText>
          {Lingui.trans(Lingui.msgTag`Tell us a little more`)}
        </TextFieldUi.LabelText>
        <TextFieldUi.Root>
          <TextFieldUi.ControlledInput
            label={Bindings.JsValue.isTruthy(name)
              ? l(Lingui.msgTag`${Lingui.Text(name)}'s favorite feeds and people - join me!`)
              : l(Lingui.msgTag`My favorite feeds and people - join me!`)}
            value=state.description
            onChangeText={description => dispatch(SetDescription({description: description}))}
            multiline=true
            style={Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(150.)})}
          />
        </TextFieldUi.Root>
      </View>
    </View>
  </ScreenTransitionUi>
})

let make = \"StepDetails"
