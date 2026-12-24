module Style = Bindings.NativeStyle

type props = {children?: React.element, style?: Style.t}
@get external styleValue: props => Style.t = "style"

// Keep React Compiler's automatic memoization for lowered JSX-only components.
let \"Fill" = React.component(@directive("'use memo'") (props: props) => {
  let children = props.children
  let style = styleValue(props)
  <Bindings.NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, style])}>
    {children->Option.getOr(Bindings.ReactElements.undefined)}
  </Bindings.NativeView>
})

let make = \"Fill"
