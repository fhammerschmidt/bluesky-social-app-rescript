module Ui = RescriptUi
open MenuTypes

let useMenuContext = MenuContext.useMenuContext

let useMenuControl = (): DialogTypes.control => {
  let id = React.useId()
  let (isOpen, setIsOpen) = ReactState.useBoolState(false)
  React.useMemo3((): DialogTypes.control => {
    id,
    ref: {React.current: Nullable.null},
    isOpen,
    open_: _ => setIsOpen(true),
    close: callback => {
      setIsOpen(false)
      callback->Option.forEach(callback => Timer.setTimeoutDefault(callback)->ignore)
    },
  }, (id, isOpen, setIsOpen))
}

module Portal = {
  type props = {children: React.element}
  @module("#/components/Portal") external make: React.component<props> = "Portal"
}

module RootView = {
  @react.componentWithProps
  let make = ({?children, ?control}: rootProps) => {
    let {translate} = Lingui.useLingui()
    let defaultControl = useMenuControl()
    let context = React.useMemo2(
      (): context => {control: control->Option.getOr(defaultControl)},
      (control, defaultControl),
    )
    let open_ = context.control.isOpen->Option.getOr(false)
    let onOpenChange = React.useCallback1(openNext => {
      if open_ && !openNext {
        DialogTypes.closeControl(context.control)
      } else if !open_ && openNext {
        DialogTypes.openControl(context.control)
      }
    }, [context.control])
    <MenuContext.Provider value={Nullable.make(context)}>
      {open_
        ? <Portal>
            {React.jsx(
              NativePressable.raw,
              dict{
                "style": JsValue.toUnknown([Ui.fixed, Ui.inset0, Ui.z50]),
                "onPress": JsValue.toUnknown(() => DialogTypes.closeControl(context.control)),
                "accessibilityHint": JsValue.toUnknown(""),
                "accessibilityLabel": JsValue.toUnknown(
                  translate(Lingui.msgTag`Context menu backdrop, click to close the menu.`),
                ),
              },
            )}
          </Portal>
        : ReactElements.falseNode}
      <RadixDropdownMenu.Root open_=context.control.isOpen onOpenChange>
        {MenuTypes.children(children)}
      </RadixDropdownMenu.Root>
    </MenuContext.Provider>
  }
}

// Radix passes open host props, including its ref and original render
// callback. Preserve the actual spread rather than enumerating its fields.
type passProps = {children: dict<unknown> => React.element}
external asPassFields: passProps => dict<unknown> = "%identity"
type refOverride = {ref: ReactRef.t<NativeView.node>}

module TriggerPassThrough = {
  let make = ReactState.forwardRefWithRefs((props: passProps, ref: ReactRef.t<NativeView.node>) => {
    props.children(ObjectSpread.copyUpdate(asPassFields(props), (): refOverride => {ref: ref}))
  })
}

ReactState.setComponentDisplayName(TriggerPassThrough.make, "RadixTriggerPassThrough")

type triggerOverrides = {
  onPointerDown: option<unknown>,
  onPress: unit => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onMouseEnter: unit => unit,
  onMouseLeave: unit => unit,
  accessibilityHint: option<string>,
  accessibilityLabel: string,
  accessibilityRole: string,
}

external triggerHostFields: dict<unknown> => webTriggerHostProps = "%identity"

module TriggerView = {
  @react.componentWithProps
  let make = ({children, label, ?role, ?hint}: triggerProps) => {
    let {control} = useMenuContext()
    let {
      state: hovered,
      onIn: onMouseEnter,
      onOut: onMouseLeave,
    } = UseInteractionState.useInteractionState()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    <RadixDropdownMenu.Trigger asChild=true>
      <TriggerPassThrough>
        {props => {
          let overrides: triggerOverrides = {
            onPointerDown: None,
            onPress: () => {
              switch BrowserNavigation.globalEvent {
              | BrowserNavigation.Keyboard(_) => ()
              | _ =>
                if control.isOpen === Some(true) {
                  DialogTypes.closeControl(control)
                } else {
                  DialogTypes.openControl(control)
                }
              }
            },
            onFocus,
            onBlur,
            onMouseEnter,
            onMouseLeave,
            accessibilityHint: hint,
            accessibilityLabel: label,
            accessibilityRole: role->Option.getOr("button"),
          }
          children(
            Web({
              control,
              state: {hovered, focused, pressed: false},
              props: triggerHostFields(ObjectSpread.copyUpdate(props, () => overrides)),
            }),
          )
        }}
      </TriggerPassThrough>
    </RadixDropdownMenu.Trigger>
  }
}

module OuterView = {
  @react.componentWithProps
  let make = ({?children, ?style, ?onCloseAutoFocus}: outerProps) => {
    let theme = Ui.useTheme()
    let {reduceMotionEnabled} = Ui.useA11y()
    let contentRef = React.useRef(Nullable.null)
    let onPointerDownOutside = (event: RadixDropdownMenu.outsideEvent) => {
      let triggerId =
        contentRef.current
        ->Nullable.toOption
        ->Option.flatMap(node => BrowserNavigation.targetAttribute(node, "aria-labelledby"))
      switch (triggerId, event.detail.originalEvent.target) {
      | (Some(id), BrowserPointer.Element(target)) if id !== "" =>
        if (
          Option.isSome(
            BrowserNavigation.closest(
              target :> Dom.element,
              "#" ++ BrowserNavigation.escapeSelector(id),
            ),
          )
        ) {
          RadixDropdownMenu.preventOutsideDefault(event)
        }
      | _ => ()
      }
    }
    <RadixDropdownMenu.Portal>
      <RadixDropdownMenu.Content
        ref={ReactRef.Object(contentRef)}
        sideOffset=5.
        collisionPadding={{left: 5., right: 5., bottom: 5.}}
        loop=true
        ariaLabel="Test"
        onCloseAutoFocus=?{onCloseAutoFocus}
        onPointerDownOutside
        className="dropdown-menu-transform-origin dropdown-menu-constrain-size"
      >
        <NativeView
          style={Style.Array([
            Ui.roundedSm,
            Ui.pXs,
            Ui.border,
            Style.Object(
              Ui.themeName(theme) === "light" ? theme.atoms.bg : theme.atoms.bg_contrast_25,
            ),
            Style.Object(Ui.shadowMd(theme.atoms)),
            Style.Object(theme.atoms.border_contrast_low),
            Ui.overflowAuto,
            !reduceMotionEnabled ? Ui.zoomFadeIn : Style.False,
            styleOrUndefined(style),
          ])}
        >
          {MenuTypes.children(children)}
        </NativeView>
      </RadixDropdownMenu.Content>
    </RadixDropdownMenu.Portal>
  }
}

type itemOverrides = {
  className: string,
  accessibilityHint: string,
  accessibilityLabel: string,
  onPress: NativeEvents.gestureResponderEvent => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  style: dict<unknown>,
  onMouseEnter: unit => unit,
  onMouseLeave: unit => unit,
  children: React.element,
}

module ItemView = {
  @react.componentWithProps
  let make = (props: itemProps) => {
    let {?children, label, onPress, ?destructive} = props
    let destructive = destructive->Option.getOr(false)
    let style = styleOrUndefined(props.style)
    let rest = JsObject.omitBabelRest(
      props,
      ["children", "label", "onPress", "style", "destructive"],
    )
    let theme = Ui.useTheme()
    let {control} = useMenuContext()
    let {
      state: hovered,
      onIn: onMouseEnter,
      onOut: onMouseLeave,
    } = UseInteractionState.useInteractionState()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let isDisabled = isRestDisabled(rest)
    let overrides: itemOverrides = {
      className: "radix-dropdown-item",
      accessibilityHint: "",
      accessibilityLabel: label,
      onPress: event => {
        onPress(event)
        if !NativeEvents.defaultPrevented(event) {
          DialogTypes.closeControl(control)
        }
      },
      onFocus,
      onBlur,
      style: Ui.flattenStyleObject(
        Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.gapLg,
          Ui.pySm,
          Ui.roundedXs,
          Ui.overflowHidden,
          Style.Object(
            dict{"minHeight": JsValue.toUnknown(32.), "paddingHorizontal": JsValue.toUnknown(10.)},
          ),
          Ui.web(Style.Object(dict{"outline": JsValue.toUnknown(0.)})),
          (hovered || focused) && !isDisabled
            ? Style.Array([
                Ui.web(Style.Object(dict{"outline": JsValue.toUnknown("0 !important")})),
                Style.Object(
                  Ui.themeName(theme) === "light"
                    ? theme.atoms.bg_contrast_25
                    : Ui.bgContrast50(theme.atoms),
                ),
              ])
            : Style.False,
          style,
        ]),
      ),
      onMouseEnter,
      onMouseLeave,
      children: <MenuContext.ItemProvider
        value={Nullable.make(({disabled: isDisabled, destructive}: itemContext))}
      >
        {MenuTypes.children(children)}
      </MenuContext.ItemProvider>,
    }
    <RadixDropdownMenu.Item asChild=true>
      {React.jsx(NativePressable.raw, ObjectSpread.copyUpdate(rest, () => overrides))}
    </RadixDropdownMenu.Item>
  }
}

module ItemTextView = {
  @react.componentWithProps
  let make = ({?children, ?style}: itemTextProps) => {
    let theme = Ui.useTheme()
    let context = MenuContext.useMenuItemContext()
    <Typography
      style={Style.Array(
        Array.concat(
          [
            Ui.flex1,
            Ui.fontSemiBold,
            Style.Object(theme.atoms.text_contrast_high),
            styleOrUndefined(style),
          ],
          textColor(theme, context),
        ),
      )}
    >
      {MenuTypes.children(children)}
    </Typography>
  }
}

module ItemIconView = {
  @react.componentWithProps
  let make = ({icon, ?position, ?fill}: itemIconProps) => {
    let theme = Ui.useTheme()
    let context = MenuContext.useMenuItemContext()
    let position = position->Option.getOr(#left)
    <NativeView
      style={Style.Array([
        position === #left ? Style.Object(dict{"marginLeft": JsValue.toUnknown(-2.)}) : Style.False,
        position === #right
          ? Style.Object(
              dict{"marginRight": JsValue.toUnknown(-2.), "marginLeft": JsValue.toUnknown(12.)},
            )
          : Style.False,
      ])}
    >
      {React.jsx(
        icon,
        dict{
          "size": JsValue.toUnknown("md"),
          "fill": JsValue.toUnknown(iconColor(theme, context, fill)),
        },
      )}
    </NativeView>
  }
}

module ItemRadioView = RadioView

module ContainerItemView = {
  @react.componentWithProps
  let make = (_: containerItemProps) => React.null
}

module LabelTextView = {
  @react.componentWithProps
  let make = ({children, ?style}: labelProps) => {
    let theme = Ui.useTheme()
    <Typography
      style={Style.Array([
        Ui.fontSemiBold,
        Ui.pSm,
        Style.Object(Ui.textContrastLow(theme.atoms)),
        Ui.leadingSnug,
        Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(10.)}),
        styleOrUndefined(style),
      ])}
    >
      {children}
    </Typography>
  }
}

module GroupView = {
  @react.componentWithProps
  let make = ({?children}: groupProps) => MenuTypes.children(children)
}

module DividerView = {
  type props = {}

  @react.componentWithProps
  let make = (_: props) => {
    let theme = Ui.useTheme()
    <RadixDropdownMenu.Separator
      style={Ui.flattenToCSS([
        Ui.myXs,
        Style.Object(theme.atoms.bg_contrast_100),
        Ui.flexShrink0,
        Style.Object(dict{"height": JsValue.toUnknown(1.)}),
      ])}
    />
  }
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"Outer" = OuterView.make
let \"Item" = ItemView.make
let \"ItemText" = ItemTextView.make
let \"ItemIcon" = ItemIconView.make
let \"ItemRadio" = ItemRadioView.make
let \"ContainerItem" = ContainerItemView.make
let \"LabelText" = LabelTextView.make
let \"Group" = GroupView.make
let \"Divider" = DividerView.make
