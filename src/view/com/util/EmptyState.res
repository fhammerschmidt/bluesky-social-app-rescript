module Style = NativeStyle
module Ui = RescriptUi

// React components (including forwardRef objects) and elements can both be
// opaque JS objects. The actual EmptyState decides how to render the icon;
// preserve the original value rather than tagging or inspecting it here.
type icon
external componentIcon: React.component<'props> => icon = "%identity"
external elementIcon: React.element => icon = "%identity"
@inline let componentProp = component => Null.make(componentIcon(component))

// The ReScript construction surface for EmptyStateButtonProps. The original
// ButtonProps are open at the JS boundary; forward the entire supplied record
// unchanged (including additional native/accessibility fields from TS).
type button<'onPress> = {
  label: string,
  text: string,
  icon?: TEMPLATE.icon,
  onPress?: 'onPress,
  onLongPress?: 'onPress,
  onPressIn?: 'onPress,
  onPressOut?: 'onPress,
  color?: [
    | #primary
    | #secondary
    | #secondary_inverted
    | #negative
    | #primary_subtle
    | #negative_subtle
  ],
  size?: [#tiny | #small | #medium | #large],
  variant?: [#solid | #outline | #ghost],
  shape?: [#round | #square | #rectangular | #default],
  disabled?: bool,
  testID?: string,
  style?: NativeStyle.t,
  hoverStyle?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlopInput,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  accessibilityValue?: NativeEvents.accessibilityValue,
  accessibilityActions?: array<NativeEvents.accessibilityActionInfo>,
  onAccessibilityAction?: NativeEvents.accessibilityActionEvent => unit,
  onAccessibilityEscape?: unit => unit,
  onHoverIn?: ReactEvent.Mouse.t => unit,
  onHoverOut?: ReactEvent.Mouse.t => unit,
  onFocus?: NativeEvents.focusEvent => unit,
  onBlur?: NativeEvents.focusEvent => unit,
  tabIndex?: int,
  @as("PressableComponent") pressableComponent?: NativeControls.pressableComponent,
}

type props<'onPress> = {
  testID?: string,
  icon?: Null.t<icon>,
  iconSize?: [#xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"],
  iconColor?: string,
  message: string,
  style?: NativeStyle.t,
  textStyle?: NativeStyle.t,
  button?: button<'onPress>,
}

type iconProps = {
  size: [#xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"],
  style: {color: string},
}

type renderedIcon =
  | NoIcon
  | Placeholder
  | Element(React.element)
  | Component(React.component<iconProps>)

// Only inspect the actual React component-or-element foreign boundary;
// these views follow the same runtime checks as the original.
external asElement: icon => React.element = "%identity"
external asComponent: icon => React.component<iconProps> = "%identity"

let classifyIcon = icon =>
  switch icon {
  | None => Placeholder
  | Some(Null.Null) => NoIcon
  | Some(Null.Value(icon)) =>
    if !JsValue.isTruthy(icon) {
      Placeholder
    } else if React.isValidElement(icon) {
      Element(asElement(icon))
    } else if (
      typeof(icon) == #function || (typeof(icon) == #object && JsObject.hasProperty(icon, "render"))
    ) {
      Component(asComponent(icon))
    } else {
      Placeholder
    }
  }

@val @scope("Object")
external withChildren: (
  @as(json`{}`) _,
  button<'onPress>,
  {children: React.element},
) => Button.nodeProps = "assign"

@react.componentWithProps
let make = (
  {?testID, ?icon, ?iconSize, ?iconColor, message, ?style, ?textStyle, ?button}: props<'onPress>,
) => {
  let theme = Ui.useTheme()
  let {gtMobile, gtTablet} = Breakpoints.useBreakpoints()
  let icon = classifyIcon(icon)
  let renderIcon = switch icon {
  | NoIcon => React.null
  | Element(element) => element
  | Component(component) =>
    React.jsx(
      component,
      {
        size: iconSize->Option.getOr(#"3xl"),
        style: {color: iconColor->Option.getOr(Ui.color(theme.atoms.text_contrast_low))},
      },
    )
  | Placeholder =>
    React.jsx(
      SvgIconEditBig.\"EditBig_Stroke1_Corner0_Rounded",
      dict{
        "size": JsValue.toUnknown("2xl"),
        "fill": JsValue.toUnknown(Ui.color(theme.atoms.text_contrast_medium)),
      },
    )
  }
  <NativeView ?testID style={Style.Array([Ui.wFull, style->Option.getOr(Style.Undefined)])}>
    <NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.selfCenter,
        Ui.roundedFull,
        Ui.mt5xl,
        Style.Object(dict{"height": JsValue.toUnknown(64), "width": JsValue.toUnknown(64)}),
        switch icon {
        | Element(_) => Ui.bgTransparent
        | _ =>
          Style.Array([
            gtTablet ? Style.Object(dict{"marginTop": JsValue.toUnknown(50)}) : Style.False,
          ])
        },
      ])}
    >
      {renderIcon}
    </NativeView>
    <Ui.Text
      style={Style.Array([
        Style.Object(theme.atoms.text_contrast_high),
        Style.Object(dict{"maxWidth": JsValue.toUnknown(gtMobile ? "40%" : "60%")}),
        Ui.ptXs,
        Ui.fontMedium,
        Ui.textMd,
        Ui.leadingSnug,
        Ui.textCenter,
        Ui.selfCenter,
        button->Option.isNone ? Ui.mb5xl : Style.False,
        textStyle->Option.getOr(Style.Undefined),
      ])}
    >
      {React.string(message)}
    </Ui.Text>
    {switch button {
    | None => ReactElements.undefined
    | Some(button) =>
      <NativeView style={Style.Array([Ui.flexShrink, Ui.mtMd, Ui.selfCenter, Ui.mb5xl])}>
        {React.jsxs(
          Button.make,
          withChildren(
            button,
            {
              children: React.array([
                switch button.icon {
                | Some(icon) => <Button.Icon icon />
                | None => ReactElements.undefined
                },
                <Button.Text>{React.string(button.text)}</Button.Text>,
              ]),
            },
          ),
        )}
      </NativeView>
    }}
  </NativeView>
}

let \"EmptyState" = make
