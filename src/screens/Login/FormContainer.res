module Style = NativeStyle

type props = {testID?: string, titleText?: React.element, children: React.element, style?: Style.t}

@react.componentWithProps
let make = ({?testID, ?titleText, children, ?style}: props) => {
  let {gtMobile} = RescriptUi.useBreakpoints()
  let gutter = RescriptUi.useWideGutters((0.0, #wide))
  <NativeView
    ?testID
    style={Style.Array([
      RescriptUi.gapMd,
      RescriptUi.flex1,
      gtMobile ? Style.False : gutter,
      style->Option.getOr(Style.Undefined),
    ])}
  >
    {switch titleText {
    | Some(title) if !gtMobile && JsValue.isTruthy(title) =>
      <RescriptUi.Text style={Style.Array([RescriptUi.text3Xl, RescriptUi.fontBold])}>
        {title}
      </RescriptUi.Text>
    | _ => React.null
    }}
    {children}
  </NativeView>
}

let \"FormContainer" = make
