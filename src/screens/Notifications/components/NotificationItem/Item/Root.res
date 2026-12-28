module Style = NativeStyle

let rowGutter = RescriptUi.spaceMd
let rowGap = RescriptUi.spaceMd
let \"ROW_GUTTER" = rowGutter
let \"ROW_GAP" = rowGap

type itemContext = {isRead: bool}
let itemContext = React.createContext({isRead: true})

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

module SuppressHoverProvider = {
  let make = React.Context.provider(Hover.suppressHoverContext)
}

let useItemContext = () => React.useContext(itemContext)

let useRowBackgroundColor = isRead => {
  let theme = RescriptUi.useTheme()
  if isRead {
    RescriptUi.backgroundColor(theme.atoms.bg)
  } else if RescriptUi.themeName(theme) === "dim" {
    "#071F40"
  } else {
    RescriptUi.primary25(theme.palette)
  }
}

let useItemBackgroundColor = () => useRowBackgroundColor(useItemContext().isRead)

module WebAuxClickWrapper = {
  type props = {children: React.element}

  @module("#/view/com/util/WebAuxClickWrapper")
  external make: React.component<props> = "WebAuxClickWrapper"
}

type linkOptions = {to: string, displayText: string}
type followLink = {onPress: NativeEvents.gestureResponderEvent => unit}
@module("#/components/Link") external useLink: linkOptions => followLink = "useLink"

@react.component
let make = (
  ~href,
  ~isRead,
  ~label=?,
  ~hint=?,
  ~accessible=true,
  ~accessibilityRole=#link,
  ~expanded=?,
  ~accessibilityActions=?,
  ~onAccessibilityAction=?,
  ~onBeforePress=?,
  ~onPress=?,
  ~style=?,
  ~testID=?,
  ~children,
) => {
  let backgroundColor = useRowBackgroundColor(isRead)
  let {hover, hoverProps, setSuppressed} = Hover.useRowHover()
  let {onPress: followLink} = useLink({to: href, displayText: ""})
  <ItemProvider value={{isRead: isRead}}>
    <SuppressHoverProvider value=setSuppressed>
      <WebAuxClickWrapper>
        <NativePressable.NavigationRow
          testID=?testID
          accessible
          accessibilityRole
          accessibilityLabel=?label
          accessibilityHint=?hint
          ariaExpanded=?expanded
          accessibilityActions=?accessibilityActions
          onAccessibilityAction=?onAccessibilityAction
          onPress={event =>
            switch onPress {
            | Some(onPress) => onPress(event)->ignore
            | None =>
              onBeforePress->Option.forEach(f => f())
              followLink(event)->ignore
            }}
          onPointerEnter=hoverProps.onPointerEnter
          onPointerLeave=hoverProps.onPointerLeave
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignStart,
            RescriptUi.wFull,
            RescriptUi.pyMd,
            Style.Object(
              dict{
                "gap": JsValue.toUnknown(rowGap),
                "paddingHorizontal": JsValue.toUnknown(rowGutter),
                "backgroundColor": JsValue.toUnknown(backgroundColor),
              },
            ),
            style->Option.getOr(Style.Undefined),
          ])}
        >
          <SubtleHover hover />
          {children}
        </NativePressable.NavigationRow>
      </WebAuxClickWrapper>
    </SuppressHoverProvider>
  </ItemProvider>
}

let \"Root" = make

module ContentView = {
  @react.component
  let make = (~style=?, ~children) =>
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.gapXs,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </NativeView>
}

let \"Content" = ContentView.make

module TrailingView = {
  @react.component
  let make = (~style=?, ~children) =>
    <NativeView style={Style.Array([RescriptUi.flexShrink0, style->Option.getOr(Style.Undefined)])}>
      {children}
    </NativeView>
}

let \"Trailing" = TrailingView.make
