module Ui = RescriptUi
module Style = NativeStyle
open SelectTypes

let context: React.Context.t<Nullable.t<string>> = React.createContext(Nullable.null)
ReactState.setContextDisplayName(context, "SelectSelectedValueContext")

module Provider = {
  let make = React.Context.provider(context)
}

module RootView = {
  @react.componentWithProps
  let make = (props: root) =>
    <Provider value={Nullable.fromOption(props.value)}>
      <RadixSelect.Root {...props} />
    </Provider>
}

// Radix passes an open set of host props, including ref and children.
// Preserve the actual forwarded fields and original callback, not a reconstruction.
type passProps = {children: option<RadixSelect.triggerHost => React.element>}
external rawPassProps: passProps => dict<unknown> = "%identity"
external hostProps: dict<unknown> => RadixSelect.triggerHost = "%identity"
type refOverride = {ref: ReactRef.t<NativeView.node>}

module TriggerPassThrough = {
  let make = ReactState.forwardRefWithRefs((props: passProps, ref: ReactRef.t<NativeView.node>) =>
    switch props.children {
    | Some(render) =>
      render(hostProps(ObjectSpread.copyUpdate(rawPassProps(props), (): refOverride => {ref: ref})))
    | None => ReactElements.undefined
    }
  )
}

ReactState.setComponentDisplayName(TriggerPassThrough.make, "RadixTriggerPassThrough")
external rawTriggerHost: RadixSelect.triggerHost => dict<unknown> = "%identity"
external triggerHost: dict<unknown> => webHost = "%identity"

type triggerOverrides = {
  onPress: unit => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onMouseEnter: unit => unit,
  onMouseLeave: unit => unit,
  accessibilityLabel: string,
}

module TriggerView = {
  @react.componentWithProps
  let make = ({children, label}: trigger) => {
    let theme = Ui.useTheme()
    let {
      state: hovered,
      onIn: onMouseEnter,
      onOut: onMouseLeave,
    } = UseInteractionState.useInteractionState()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    ReactElements.RenderChild.fold(
      children,
      ~renderer=render =>
        <RadixSelect.Trigger asChild=true>
          <TriggerPassThrough
            children={Some(
              props =>
                render(
                  Web({
                    state: {hovered, focused, pressed: false},
                    props: triggerHost(
                      ObjectSpread.copyUpdate(rawTriggerHost(props), (): triggerOverrides => {
                        onPress: props.onClick,
                        onFocus,
                        onBlur,
                        onMouseEnter,
                        onMouseLeave,
                        accessibilityLabel: label,
                      }),
                    ),
                  }),
                ),
            )}
          />
        </RadixSelect.Trigger>,
      ~node=child =>
        <RadixSelect.Trigger
          onFocus
          onBlur
          onMouseEnter
          onMouseLeave
          style={Ui.flattenToCSS([
            Ui.flex,
            Ui.relative,
            Style.Object(Ui.bgContrast50(theme.atoms)),
            Ui.alignCenter,
            Ui.gapSm,
            Ui.justifyBetween,
            Ui.pySm,
            Ui.pxMd,
            Ui.pointer,
            Style.Object(
              dict{
                "borderRadius": JsValue.toUnknown(10),
                "maxWidth": JsValue.toUnknown(400),
                "outline": JsValue.toUnknown(0),
                "borderWidth": JsValue.toUnknown(1),
                "borderStyle": JsValue.toUnknown("solid"),
                "borderColor": JsValue.toUnknown(
                  focused ? theme.palette.primary_500 : theme.palette.contrast_50,
                ),
              },
            ),
          ])}
        >
          {child}
        </RadixSelect.Trigger>,
    )
  }
}

external valueProps: dict<unknown> => RadixSelect.Value.props = "%identity"
type valueOverride = {children: React.element}

module ValueTextView = {
  @react.componentWithProps
  let make = (props: value<'item>) => {
    let {?children, ?webOverrideValue, ?style} = props
    let content = switch (webOverrideValue, children) {
    | (Some(value), Some(render)) if JsValue.isTruthy(JsValue.toUnknown(value)) => render(value)
    | _ => ReactElements.undefined
    }
    let rest = JsObject.omitBabelRest(props, ["children", "webOverrideValue", "style"])
    <Typography ?style>
      <RadixSelect.Value
        {...valueProps(ObjectSpread.copyUpdate(rest, (): valueOverride => {children: content}))}
      />
    </Typography>
  }
}

module IconView = {
  @react.componentWithProps
  let make = ({?style}: icon) => {
    let theme = Ui.useTheme()
    <RadixSelect.Icon>
      {React.jsx(
        SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
        dict{
          "style": JsValue.toUnknown([Style.Object(theme.atoms.text), styleOrUndefined(style)]),
          "size": JsValue.toUnknown("xs"),
        },
      )}
    </RadixSelect.Icon>
  }
}

let icon = (component: TEMPLATE.icon, size: string, style: Style.t) =>
  React.jsx(component, dict{"style": JsValue.toUnknown(style), "size": JsValue.toUnknown(size)})

module ContentView = {
  @react.componentWithProps
  let make = ({items, renderItem, ?valueExtractor}: content<'a>) => {
    let theme = Ui.useTheme()
    let selectedValue = React.useContext(context)
    let {reduceMotionEnabled} = Ui.useA11y()
    let valueExtractor = valueExtractor->Option.getOr(defaultValueExtractor)
    let scroll = [Ui.absolute, Ui.flex, Ui.alignCenter, Ui.justifyCenter, Ui.roundedSm, Ui.z10]
    let backgroundColor = Ui.backgroundColor(theme.atoms.bg)
    let up = Array.concat(
      scroll,
      [
        Ui.ptSm,
        Ui.pbLg,
        Style.Object(
          dict{
            "top": JsValue.toUnknown(0),
            "left": JsValue.toUnknown(0),
            "right": JsValue.toUnknown(0),
            "borderBottomLeftRadius": JsValue.toUnknown(0),
            "borderBottomRightRadius": JsValue.toUnknown(0),
            "background": JsValue.toUnknown(
              `linear-gradient(to bottom, ${backgroundColor} 0%, transparent 100%)`,
            ),
          },
        ),
      ],
    )
    let down = Array.concat(
      scroll,
      [
        Ui.ptLg,
        Ui.pbSm,
        Style.Object(
          dict{
            "bottom": JsValue.toUnknown(0),
            "left": JsValue.toUnknown(0),
            "right": JsValue.toUnknown(0),
            "borderBottomLeftRadius": JsValue.toUnknown(0),
            "borderBottomRightRadius": JsValue.toUnknown(0),
            "background": JsValue.toUnknown(
              `linear-gradient(to top, ${backgroundColor} 0%, transparent 100%)`,
            ),
          },
        ),
      ],
    )
    <RadixSelect.Portal>
      <RadixSelect.Content
        style={Ui.flattenToCSS([Style.Object(theme.atoms.bg), Ui.roundedSm, Ui.overflowHidden])}
        position=#popper
        align=#center
        sideOffset=5.0
        className="radix-select-content"
        onKeyDown=RadixSelect.stopPropagation
      >
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Ui.border,
            Style.Object(theme.atoms.border_contrast_low),
            Ui.roundedSm,
            Ui.overflowHidden,
            whenStyle(!reduceMotionEnabled, Ui.zoomFadeIn),
          ])}
        >
          <RadixSelect.ScrollUpButton style={Ui.flattenToCSS(up)}>
            {icon(
              SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded",
              "xs",
              Style.Array([Style.Object(theme.atoms.text)]),
            )}
          </RadixSelect.ScrollUpButton>
          <RadixSelect.Viewport style={Ui.flattenToCSS([Ui.pXs])}>
            {React.array(
              items->Array.mapWithIndex((item, index) =>
                <React.Fragment key={valueExtractor(item)}>
                  {renderItem(item, index, selectedValue)}
                </React.Fragment>
              ),
            )}
          </RadixSelect.Viewport>
          <RadixSelect.ScrollDownButton style={Ui.flattenToCSS(down)}>
            {icon(
              SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
              "xs",
              Style.Array([Style.Object(theme.atoms.text)]),
            )}
          </RadixSelect.ScrollDownButton>
        </NativeView>
      </RadixSelect.Content>
    </RadixSelect.Portal>
  }
}

let itemContext: React.Context.t<itemContext> = React.createContext({
  hovered: false,
  focused: false,
  pressed: false,
  selected: false,
})

ReactState.setContextDisplayName(itemContext, "SelectItemContext")
let useItemContext = () => React.useContext(itemContext)

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

module ItemView = {
  @react.componentWithProps
  let make = ({?ref, value, ?style, children}: item) => {
    let theme = Ui.useTheme()
    let {
      state: hovered,
      onIn: onMouseEnter,
      onOut: onMouseLeave,
    } = UseInteractionState.useInteractionState()
    let selected = React.useContext(context) === Nullable.make(value)
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let ctx = React.useMemo3(
      () => {hovered, focused, pressed: false, selected},
      (hovered, focused, selected),
    )
    <RadixSelect.Item
      ?ref
      value
      onMouseEnter
      onMouseLeave
      onFocus
      onBlur
      style={Ui.flattenToCSS([
        Style.Object(theme.atoms.text),
        Ui.relative,
        Ui.flex,
        Style.Object(
          dict{
            "minHeight": JsValue.toUnknown(25),
            "paddingLeft": JsValue.toUnknown(30),
            "paddingRight": JsValue.toUnknown(8),
          },
        ),
        Ui.userSelectNone,
        Ui.alignCenter,
        Ui.roundedXs,
        Ui.py2xs,
        Ui.textSm,
        Style.Object(dict{"outline": JsValue.toUnknown(0)}),
        whenStyle(
          hovered || focused,
          Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)}),
        ),
        whenStyle(selected, Style.Array([Ui.fontSemiBold])),
        Ui.transitionColor,
        styleOrUndefined(style),
      ])}
    >
      <ItemProvider value=ctx>{children}</ItemProvider>
    </RadixSelect.Item>
  }
}

module ItemTextView = {
  @react.componentWithProps
  let make = ({children, ?style}: itemText) =>
    <RadixSelect.ItemText asChild=true>
      <Typography
        style={Style.Object(
          Ui.flattenStyleObject(
            Style.Array([
              styleOrUndefined(style),
              Style.Object(dict{"pointerEvents": JsValue.toUnknown("inherit")}),
            ]),
          ),
        )}
      >
        {children}
      </Typography>
    </RadixSelect.ItemText>
}

module ItemIndicatorView = {
  @react.componentWithProps
  let make = ({icon: ?component}: itemIndicator) =>
    <RadixSelect.ItemIndicator
      style={Ui.flattenToCSS([
        Ui.absolute,
        Style.Object(dict{"left": JsValue.toUnknown(0), "width": JsValue.toUnknown(30)}),
        Ui.flex,
        Ui.alignCenter,
        Ui.justifyCenter,
      ])}
    >
      {React.jsx(
        component->Option.getOr(SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"),
        dict{"size": JsValue.toUnknown("sm")},
      )}
    </RadixSelect.ItemIndicator>
}

module SeparatorView = {
  @react.componentWithProps
  let make = (_: empty) => {
    let theme = Ui.useTheme()
    <RadixSelect.Separator
      style={Ui.flattenToCSS([
        Style.Object(
          dict{
            "height": JsValue.toUnknown(1),
            "backgroundColor": JsValue.toUnknown(Ui.borderColor(theme.atoms.border_contrast_low)),
          },
        ),
        Ui.myXs,
        Ui.wFull,
      ])}
    />
  }
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"ValueText" = ValueTextView.make
let \"Icon" = IconView.make
let \"Content" = ContentView.make
let \"Item" = ItemView.make
let \"ItemText" = ItemTextView.make
let \"ItemIndicator" = ItemIndicatorView.make
let \"Separator" = SeparatorView.make
