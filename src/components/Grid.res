module Style = NativeStyle
type context = {gap: float}
let context = React.createContext({gap: 0.})
ReactState.setContextDisplayName(context, "GridContext")

module Provider = {
  let make = React.Context.provider(context)
}

module Row = {
  @react.component
  let make = (~children, ~gap=0., ~style=Style.Undefined) => {
    let value = React.useMemo1((): context => {gap: gap}, [gap])
    <Provider value>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.flex1,
          Style.Object(
            dict{
              "marginLeft": JsValue.toUnknown(-gap / 2.),
              "marginRight": JsValue.toUnknown(-gap / 2.),
            },
          ),
          style,
        ])}
      >
        {children}
      </NativeView>
    </Provider>
  }
}

module Col = {
  @react.component
  let make = (~children, ~width=1., ~style=Style.Undefined) => {
    let {gap} = React.useContext(context)
    <NativeView
      style={Style.Array([
        RescriptUi.flexCol,
        Style.Object(
          dict{
            "paddingLeft": JsValue.toUnknown(gap / 2.),
            "paddingRight": JsValue.toUnknown(gap / 2.),
            "width": JsValue.toUnknown(Float.toString(width * 100.) ++ "%"),
          },
        ),
        style,
      ])}
    >
      {children}
    </NativeView>
  }
}
