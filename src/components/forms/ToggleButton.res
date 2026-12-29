module Style = NativeStyle

let atom = name => Alf.atoms->Dict.getUnsafe(name)
let background = color => Style.Object(dict{"backgroundColor": JsValue.toUnknown(color)})

type groupProps = {
  children?: React.element,
  multiple?: bool,
  label: string,
  values: array<string>,
  maxSelections?: float,
  disabled?: bool,
  onChange: array<string> => unit,
}

module GroupView = {
  @react.componentWithProps
  let make = (
    {?children, ?multiple, label, values, ?maxSelections, ?disabled, onChange}: groupProps,
  ) => {
    let theme = Alf.useTheme(None)
    let child =
      <NativeView
        style={Style.Array([
          atom("w_full"),
          atom("flex_row"),
          atom("rounded_sm"),
          atom("overflow_hidden"),
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(dict{"borderWidth": JsValue.toUnknown(1)}),
        ])}
      >
        {children->Option.getOr(ReactElements.undefined)}
      </NativeView>
    <ToggleGroup
      kind={multiple->Option.getOr(false) ? #checkbox : #radio}
      label
      values
      maxSelections=?maxSelections
      disabled=?{disabled->Option.map(Null.make)}
      onChange
    >
      {child}
    </ToggleGroup>
  }
}

let \"Group" = GroupView.make

type itemProps<'result> = {
  highlightRow?: bool,
  name: string,
  @as("type") kind?: ToggleGroup.mode,
  label: string,
  value?: bool,
  disabled?: bool,
  isInvalid?: bool,
  hitSlop?: NativeEvents.hitSlopInput,
  onChange?: bool => 'result,
  testID?: string,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityState?: NativeEvents.accessibilityState,
  accessibilityValue?: NativeEvents.accessibilityValue,
  children: React.element,
}

type childProps = {children: React.element}

type styleSet = {
  baseStyles: array<Style.t>,
  hoverStyles: array<Style.t>,
  activeStyles: array<Style.t>,
}

module ButtonInner = {
  @react.componentWithProps
  let make = ({children}: childProps) => {
    let theme = Alf.useTheme(None)
    let state = ToggleItem.useItemContext()
    let {baseStyles, hoverStyles, activeStyles} = React.useMemo2(() => {
      let baseStyles = []
      let hoverStyles = [
        Style.Object(
          theme.name == #light ? theme.atoms.bg_contrast_100 : theme.atoms.bg_contrast_25,
        ),
      ]
      let activeStyles = []
      if state.selected {
        activeStyles->Array.push(background(theme.palette.contrast_800))
        hoverStyles->Array.push(background(theme.palette.contrast_800))
        if state.disabled {
          activeStyles->Array.push(background(theme.palette.contrast_500))
        }
      }
      if state.disabled {
        baseStyles->Array.push(background(theme.palette.contrast_100))
      }
      {baseStyles, hoverStyles, activeStyles}
    }, (theme, state))
    <NativeView
      style={Style.Array([
        Style.Object(
          dict{"borderLeftWidth": JsValue.toUnknown(1), "marginLeft": JsValue.toUnknown(-1)},
        ),
        atom("flex_grow"),
        atom("py_md"),
        AlfSdk.nativeStyle(Style.Object(dict{"paddingBottom": JsValue.toUnknown(10)})),
        atom("px_md"),
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Array(baseStyles),
        Style.Array(activeStyles),
        state.hovered || state.pressed ? Style.Array(hoverStyles) : Style.False,
      ])}
    >
      {children}
    </NativeView>
  }
}

type itemOverrides = {style: Style.t, children: ReactElements.RenderChild.t<ToggleItem.state>}

@val @scope("Object")
external itemWithChildren: (
  @as(json`{}`) _,
  dict<unknown>,
  itemOverrides,
) => ToggleItem.props<'result> = "assign"

module ButtonView = {
  @react.componentWithProps
  let make = ({children} as props: itemProps<'result>) => {
    // Foreign accessibility props are passed through to the underlying pressable.
    let rest = JsObject.omitBabelRest(props, ["children"])
    React.jsx(
      ToggleItem.make,
      itemWithChildren(
        rest,
        {
          style: Style.Array([atom("flex_grow"), atom("flex_1")]),
          children: ReactElements.RenderChild.node(<ButtonInner>{children}</ButtonInner>),
        },
      ),
    )
  }
}

let \"Button" = ButtonView.make

module TextView = {
  @react.componentWithProps
  let make = ({children}: childProps) => {
    let theme = Alf.useTheme(None)
    let state = ToggleItem.useItemContext()
    let textStyles = React.useMemo2(() => {
      let text = []
      if state.selected {
        text->Array.push(Style.Object(theme.atoms.text_inverted))
      }
      if state.disabled {
        text->Array.push(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}))
      }
      text
    }, (theme, state))
    <Typography
      style={Style.Array([
        atom("text_center"),
        atom("font_semi_bold"),
        Style.Object(theme.atoms.text_contrast_medium),
        Style.Array(textStyles),
      ])}
    >
      {children}
    </Typography>
  }
}

let \"ButtonText" = TextView.make
