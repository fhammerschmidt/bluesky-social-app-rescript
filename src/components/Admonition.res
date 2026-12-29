module Ui = RescriptUi
module Style = NativeStyle

type kind = [#info | #tip | #warning | #error | #apology]
type contextValue = {@as("type") kind: kind}
let context = React.createContext({kind: #info})
ReactState.setContextDisplayName(context, "AdmonitionContext")

module Provider = {
  let make = React.Context.provider(context)
}

let accent = (theme: Ui.theme, kind: kind) =>
  switch kind {
  | #info | #apology => theme.atoms.text_contrast_medium->Ui.color
  | #tip => theme.palette.primary_500
  | #warning => Ui.yellow(theme.palette)
  | #error => Ui.negative500(theme.palette)
  }

let borderColor = (theme: Ui.theme, kind: kind) =>
  switch kind {
  | #info | #apology => theme.atoms->Ui.borderContrastHigh->Ui.borderColor
  | _ => accent(theme, kind)
  }

let icon = kind =>
  switch kind {
  | #info | #tip => SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded"
  | #warning => SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
  | #error => SvgIconCircleX.\"CircleX_Stroke2_Corner0_Rounded"
  | #apology => SvgIconEmoji.\"EmojiSad_Stroke2_Corner0_Rounded"
  }

module IconView = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {kind} = React.useContext(context)
    React.jsx(
      icon(kind),
      dict{"fill": JsValue.toUnknown(accent(theme, kind)), "size": JsValue.toUnknown("md")},
    )
  }
}

type childProps = {children: React.element, style?: Style.t}
let styleOrUndefined = style => style->Option.getOr(Style.Undefined)

let rest = (props, excluded) =>
  AppEnv.isWeb
    ? JsObject.omitOwnEnumerable(props, excluded)
    : JsObject.omitBabelRest(props, excluded)

module ContentView = {
  type props = childProps

  @react.componentWithProps
  let make = (props: props) => {
    let {children, ?style} = props
    let contentStyle = React.useMemo1(
      () => Style.Array([
        Ui.gapSm,
        Ui.flex1,
        Style.Object(dict{"minHeight": JsValue.toUnknown(20)}),
        Ui.justifyCenter,
        styleOrUndefined(style),
      ]),
      [style],
    )
    let base: NativeView.props = {style: contentStyle, children}
    React.jsx(
      NativeView.make,
      ObjectSpread.copyUpdate(base, () => rest(props, ["children", "style"])),
    )
  }
}

module TextView = {
  type props = {children: React.element, style?: Style.t}

  @react.componentWithProps
  let make = (props: props) => {
    let {children, ?style} = props
    let textStyle = React.useMemo1(
      () => Style.Array([Ui.textSm, Ui.leadingSnug, Ui.prMd, styleOrUndefined(style)]),
      [style],
    )
    let forwarded: Typography.props = ObjectSpread.fromCopiedFields(
      rest(props, ["children", "style"]),
    )
    React.jsx(
      Typography.make,
      ObjectSpread.copyUpdate(forwarded, (): Typography.props => {style: textStyle, children}),
    )
  }
}

module ButtonView = {
  type props = {
    ...Button.pressable,
    label: string,
    color?: Button.color,
    shape?: Button.shape,
    style?: Style.t,
    hoverStyle?: Style.t,
    @as("PressableComponent") pressableComponent?: React.component<Button.pressRender>,
    ref?: ReactRef.t<NativeView.node>,
    children: ReactElements.RenderChild.t<Button.context>,
  }

  @react.componentWithProps
  let make = (props: props) => {
    let {children, label} = props
    let base: Button.props = {size: #tiny, children, label}
    React.jsx(Button.Render.make, ObjectSpread.copyUpdate(base, () => rest(props, ["children"])))
  }
}

module RowView = {
  type props = childProps

  @react.componentWithProps
  let make = ({children, ?style}: props) => {
    let rowStyle = React.useMemo1(
      () => Style.Array([Ui.wFull, Ui.flexRow, Ui.alignStart, Ui.gapSm, styleOrUndefined(style)]),
      [style],
    )
    <NativeView style=rowStyle>{children}</NativeView>
  }
}

type props = {children: React.element, @as("type") kind?: kind, style?: Style.t}

module OuterView = {
  type props = props

  @react.componentWithProps
  let make = ({children, ?kind, ?style}: props) => {
    let theme = Ui.useTheme()
    let {gtMobile} = Ui.useBreakpoints()
    let kind = kind->Option.getOr(#info)
    let resolvedBorder = borderColor(theme, kind)
    let background = theme.atoms.bg
    // Match the original React Compiler retained context and style arrays.
    let value = React.useMemo1((): contextValue => {kind: kind}, [kind])
    let outerStyle = React.useMemo4(
      () => Style.Array([
        gtMobile ? Ui.pMd : Ui.pSm,
        Ui.pMd,
        Ui.roundedSm,
        Ui.border,
        Style.Object(background),
        Style.Object(dict{"borderColor": JsValue.toUnknown(resolvedBorder)}),
        styleOrUndefined(style),
      ]),
      (gtMobile, background, resolvedBorder, style),
    )
    <Provider value>
      <NativeView style=outerStyle>{children}</NativeView>
    </Provider>
  }
}

@react.componentWithProps
let make = ({children, ?kind, ?style}: props) =>
  <OuterView ?kind ?style>
    <RowView>
      <IconView />
      <ContentView>
        <TextView>{children}</TextView>
      </ContentView>
    </RowView>
  </OuterView>

let \"Admonition" = make
let \"Icon" = IconView.make
let \"Content" = ContentView.make
let \"Text" = TextView.make
let \"Button" = ButtonView.make
let \"Row" = RowView.make
let \"Outer" = OuterView.make
