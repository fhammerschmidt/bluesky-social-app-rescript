module Style = NativeStyle
type props = {children?: React.element, align?: [#left | #right]}
@get external rawChildren: props => React.element = "children"

let \"GrowthHack" = React.component((props: props) => {
  let children = rawChildren(props)
  let align = props.align->Option.getOr(#right)
  let theme = RescriptUi.useTheme()
  let widthState = ReactState.useNullableFloatState(Nullable.undefined)
  let width = JsArray.pairFirst(widthState)
  let setWidth = JsArray.pairSecond(widthState)
  let appState = ThreadHeaderUi.useAppState()
  if !ThreadHeaderUi.isIos || appState !== "active" {
    children
  } else {
    let alignment = align == #right ? RescriptUi.alignEnd : RescriptUi.alignStart
    let minWidth = switch width {
    | Nullable.Value(width) => width
    | _ => ThreadHeaderUi.xlIconSize
    }
    <NativeView
      style={Style.Array([
        RescriptUi.relative,
        RescriptUi.justifyCenter,
        alignment,
        Style.Object(dict{"minWidth": JsValue.toUnknown(minWidth)}),
      ])}
    >
      <ExpoPrivacySensitive
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.z10,
          RescriptUi.flexCol,
          Style.Array(
            align == #right
              ? [RescriptUi.right0, RescriptUi.alignEnd]
              : [RescriptUi.left0, RescriptUi.alignStart],
          ),
          // Keep a concrete width so the text does not collapse, but do not
          // intercept gestures outside its content.
          Style.Object(dict{"width": JsValue.toUnknown(1000)}),
          RescriptUi.pointerEventsBoxNone,
        ])}
      >
        <NativeView
          onLayout={event => setWidth(event.nativeEvent["layout"].width)}
          style={Style.Array([
            Style.Object(theme.atoms.bg),
            // Cover the logo even when children are absent.
            Style.Object(
              dict{
                "minWidth": JsValue.toUnknown(ThreadHeaderUi.xlIconSize),
                "minHeight": JsValue.toUnknown(ThreadHeaderUi.xlIconSize),
              },
            ),
          ])}
        >
          {children}
        </NativeView>
      </ExpoPrivacySensitive>
      {React.jsx(SvgIconBrandsMark.\"Mark", dict{"size": JsValue.toUnknown("xl")})}
    </NativeView>
  }
})

let make = \"GrowthHack"
