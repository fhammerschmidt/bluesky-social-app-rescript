module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module A = AddMembersFlowUi
module P = DmProfilePickerUi

type props = {
  inputRef: P.inputRef,
  value: string,
  onChangeText: string => unit,
  onClear: unit => unit,
  onEscape: unit => unit,
}

module Root = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Icon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/forms/TextField") external make: React.component<props> = "Icon"
}

module Input = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    returnKeyType: [#search],
    inputRef: P.inputRef,
    maxLength: float,
    onKeyPress: P.keyEvent => unit,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

module ClearButton = {
  type props = {
    size: [#tiny],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    onPress: unit => unit,
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module IconSmall = {
  type props = {icon: TEMPLATE.icon, size: [#sm]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/alf") @scope("atoms") external z30: Style.t = "z_30"

let \"GifPickerHeader" = ({inputRef, value, onChangeText, onClear, onEscape}: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  <View
    style={Style.Array([
      Ui.native(A.pt4xl),
      Ui.relative,
      Ui.pbMd,
      Ui.flexRow,
      Ui.alignCenter,
      Style.Object(t.atoms.bg),
    ])}
  >
    <Root style={Ui.flex1}>
      <Icon icon={SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"} />
      <Input
        label={l(
          Lingui.msg({
            message: "Search GIFs",
            comment: "Accessibility label for the GIF search input inside the GIF picker dialog.",
          }),
        )}
        placeholder={l(
          Lingui.msg({
            message: "Search KLIPY",
            comment: "Placeholder text inside the GIF search input. KLIPY is the third-party GIF provider; keep the brand name as-is.",
          }),
        )}
        value
        onChangeText
        returnKeyType=#search
        inputRef
        maxLength=50.
        onKeyPress={e => {
          if e.nativeEvent["key"] == "Escape" {
            onEscape()
          }
        }}
      />
      {value != ""
        ? <ClearButton
            size=#tiny
            color=#secondary
            shape=#round
            style=z30
            onPress=onClear
            label={l(
              Lingui.msg({
                message: "Clear GIF search",
                comment: "Accessibility label for the X button inside the search input that clears the typed query and returns to the trending feed.",
              }),
            )}
          >
            <IconSmall icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#sm />
          </ClearButton>
        : React.null}
    </Root>
  </View>
}

let \"GifPickerHeader" = React.component(\"GifPickerHeader")
