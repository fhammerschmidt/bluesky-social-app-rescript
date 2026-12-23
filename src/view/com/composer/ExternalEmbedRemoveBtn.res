module View = Bindings.NativeView
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui

type props = {onRemove: unit => unit, style?: Style.t}
@module("#/alf") @scope("atoms") external absolute: Style.t = "absolute"
@module("#/alf") @scope("atoms") external z50: Style.t = "z_50"
@get external shadowSm: Ui.themeAtoms => Style.t = "shadow_sm"

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#small],
    variant: [#solid],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, size: [#sm]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let \"ExternalEmbedRemoveBtn" = ({onRemove, ?style}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  <View
    style={Style.Array([
      absolute,
      Style.Object(dict{"top": V.toUnknown(8.), "right": V.toUnknown(8.)}),
      z50,
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <Button
      label={l(Lingui.msg({message: "Remove attachment"}))}
      onPress=onRemove
      size=#small
      variant=#solid
      color=#secondary
      shape=#round
      style={Style.Array([t.atoms->shadowSm])}
    >
      <ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#sm />
    </Button>
  </View>
}

let \"ExternalEmbedRemoveBtn" = React.component(\"ExternalEmbedRemoveBtn")
