module Style = Bindings.NativeStyle
module Ui = RescriptUi
// The runtime Button accepts an open JS props object and either a render
// function or a React node. Narrow the function branch with native typeof.
type children = React.element
@get external children: dict<unknown> => children = "children"
external render: children => Ui.interaction => React.element = "%identity"

let renderChildren = (children, context) =>
  if typeof(children) == #function {
    render(children)(context)
  } else {
    children
  }

@get external style: dict<unknown> => Style.t = "style"
@get external disabled: dict<unknown> => option<bool> = "disabled"
@get external value: dict<unknown> => string = "value"
@get external onPress: dict<unknown> => Nullable.t<Ui.gestureEvent => unknown> = "onPress"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"
@module("#/alf") @scope("atoms") external padBottomSm: Style.t = "pb_sm"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@module("#/alf") @scope("atoms") external plLg: Style.t = "pl_lg"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"

module CopyIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}
