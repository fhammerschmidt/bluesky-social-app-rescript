module Ui = RescriptUi
open MenuTypes

let useMenuControl = Dialog.useDialogControl
let useMenuContext = MenuContext.useMenuContext

module RootView = {
  @react.componentWithProps
  let make = ({?children, ?control}: rootProps) => {
    let defaultControl = useMenuControl()
    let context = React.useMemo2(
      (): context => {control: control->Option.getOr(defaultControl)},
      (control, defaultControl),
    )
    <MenuContext.Provider value={Nullable.make(context)}>
      {MenuTypes.children(children)}
    </MenuContext.Provider>
  }
}

external openOptions: NativeEvents.gestureResponderEvent => option<DialogTypes.openOptions> =
  "%identity"

external nullableOptions: NativeEvents.gestureResponderEvent => Nullable.t<
  DialogTypes.openOptions,
> = "%identity"

module TriggerView = {
  @react.componentWithProps
  let make = ({children, label, ?role, ?hint}: triggerProps) => {
    let context = useMenuContext()
    let triggerRef = React.useRef(Nullable.null)
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let {
      state: pressed,
      onIn: onPressIn,
      onOut: onPressOut,
    } = UseInteractionState.useInteractionState()
    let onPress = event => {
      if AppEnv.isIos {
        let sourceViewTag = MenuSourceViewTag.getMenuSourceViewTag(
          JsValue.toUnknown(triggerRef.current),
          nullableOptions(event)->Nullable.toOption,
        )
        context.control.open_(Some({sourceViewTag: ?sourceViewTag}))
      } else {
        context.control.open_(openOptions(event))
      }
    }
    children(
      Native({
        control: context.control,
        state: {hovered: false, focused, pressed},
        props: {
          ref: ReactRef.Object(triggerRef),
          onPress,
          onFocus,
          onBlur,
          onPressIn,
          onPressOut,
          accessibilityHint: hint,
          accessibilityLabel: label,
          accessibilityRole: role->Option.getOr("button"),
        },
      }),
    )
  }
}

module Cancel = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let context = useMenuContext()
    <Button
      label={translate(Lingui.msgTag`Close this dialog`)}
      size=#small
      variant=#ghost
      color=#secondary
      onPress={_ => DialogTypes.closeControl(context.control)}
    >
      <Button.Text>{Lingui.trans(Lingui.msgTag`Cancel`)}</Button.Text>
    </Button>
  }
}

module OuterView = {
  @react.componentWithProps
  let make = ({?children, ?showCancel, ?popover}: outerProps) => {
    let context = useMenuContext()
    let {translate} = Lingui.useLingui()
    let options: DialogPresentationTypes.nativeOptions = {
      popover: AppEnv.isIos ? popover->Option.getOr(#adaptive) : #never,
      preventExpansion: true,
      minHeight: ?{AppEnv.isIos ? Some(128.) : None},
    }
    let options = if AppEnv.isIpad && Ui.isLiquidGlass {
      {...options, backgroundColor: "transparent"}
    } else {
      options
    }
    <Dialog.OuterView control=context.control nativeOptions=options>
      <Dialog.HandleView />
      <MenuContext.Provider value={Nullable.make(context)}>
        <Dialog.ScrollableInnerView label={translate(Lingui.msgTag`Menu`)}>
          <NativeView style={Style.Array([Ui.gapLg])}>
            {MenuTypes.children(children)}
            {AppEnv.isNative && showCancel === Some(true) ? <Cancel /> : ReactElements.falseNode}
          </NativeView>
        </Dialog.ScrollableInnerView>
      </MenuContext.Provider>
    </Dialog.OuterView>
  }
}

@get @return(nullable)
external pressHandler: itemProps => option<NativeEvents.gestureResponderEvent => unit> = "onPress"

type pressOverrides = {
  accessibilityHint: string,
  accessibilityLabel: string,
  onFocus: unit => unit,
  onBlur: unit => unit,
  onPress: NativeEvents.gestureResponderEvent => unit,
  onPressIn: NativeEvents.gestureResponderEvent => unit,
  onPressOut: NativeEvents.gestureResponderEvent => unit,
  style: Style.t,
  children: React.element,
}

module ItemView = {
  @react.componentWithProps
  let make = (props: itemProps) => {
    let {?children, label, ?destructive} = props
    let destructive = destructive->Option.getOr(false)
    let onPress = pressHandler(props)
    let style = styleOrUndefined(props.style)
    let rest = JsObject.omitBabelRest(
      props,
      ["children", "label", "style", "onPress", "destructive"],
    )
    let theme = Ui.useTheme()
    let context = useMenuContext()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let {
      state: pressed,
      onIn: onPressIn,
      onOut: onPressOut,
    } = UseInteractionState.useInteractionState()
    let press = event => {
      if AppEnv.isAndroid {
        onPress->Option.forEach(callback => callback(event))
        DialogTypes.closeControl(context.control)
      } else if AppEnv.isIos {
        context.control.close(Some(() => onPress->Option.forEach(callback => callback(event))))
      }
    }
    let isDisabled = isRestDisabled(rest)
    let overrides: pressOverrides = {
      accessibilityHint: "",
      accessibilityLabel: label,
      onFocus,
      onBlur,
      onPress: press,
      onPressIn: event => {
        onPressIn()
        NativePressable.invokePressInIfPresent(rest, event)
      },
      onPressOut: event => {
        onPressOut()
        NativePressable.invokePressOutIfPresent(rest, event)
      },
      style: Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.gapSm,
        Ui.pxMd,
        Ui.roundedMd,
        Ui.overflowHidden,
        Ui.border,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(
          dict{"minHeight": JsValue.toUnknown(44.), "paddingVertical": JsValue.toUnknown(10.)},
        ),
        style,
        (focused || pressed) && !isDisabled
          ? Style.Array([Style.Object(Ui.bgContrast50(theme.atoms))])
          : Style.False,
      ]),
      children: <MenuContext.ItemProvider
        value={Nullable.make(({disabled: isDisabled, destructive}: itemContext))}
      >
        {MenuTypes.children(children)}
      </MenuContext.ItemProvider>,
    }
    React.jsx(NativePressable.raw, JsObject.copyWithOverrides(rest, overrides))
  }
}

module ItemTextView = {
  @react.componentWithProps
  let make = (props: itemTextProps) => {
    let theme = Ui.useTheme()
    let context = MenuContext.useMenuItemContext()
    <Typography
      numberOfLines=1.
      ellipsizeMode=#middle
      style={Style.Array(
        Array.concat(
          [
            Ui.flex1,
            Ui.textMd,
            Ui.fontSemiBold,
            Style.Object(theme.atoms.text_contrast_high),
            styleOrUndefined(props.style),
          ],
          textColor(theme, context),
        ),
      )}
    >
      {MenuTypes.children(props.children)}
    </Typography>
  }
}

module ItemIconView = {
  @react.componentWithProps
  let make = ({icon, ?fill}: itemIconProps) => {
    let theme = Ui.useTheme()
    let context = MenuContext.useMenuItemContext()
    React.jsx(
      icon,
      dict{
        "size": JsValue.toUnknown("lg"),
        "fill": JsValue.toUnknown(iconColor(theme, context, fill)),
      },
    )
  }
}

module ItemRadioView = RadioView

module ContainerItemView = {
  @react.componentWithProps
  let make = (props: containerItemProps) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.gapSm,
        Ui.pxMd,
        Ui.roundedLg,
        Ui.curveContinuous,
        Ui.border,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(dict{"paddingVertical": JsValue.toUnknown(10.)}),
        styleOrUndefined(props.style),
      ])}
    >
      {props.children}
    </NativeView>
  }
}

module LabelTextView = {
  @react.componentWithProps
  let make = (props: labelProps) => {
    let theme = Ui.useTheme()
    <Typography
      style={Style.Array([
        Ui.fontSemiBold,
        Style.Object(theme.atoms.text_contrast_medium),
        Style.Object(dict{"marginBottom": JsValue.toUnknown(-8.)}),
        styleOrUndefined(props.style),
      ])}
    >
      {props.children}
    </Typography>
  }
}

type cloneProps = {style: Style.t}

module GroupView = {
  @react.componentWithProps
  let make = (props: groupProps) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.roundedLg,
        Ui.curveContinuous,
        Ui.overflowHidden,
        Ui.border,
        Style.Object(theme.atoms.border_contrast_low),
        styleOrUndefined(props.style),
      ])}
    >
      {ReactElements.flattenChildren(props.children)
      ->Array.mapWithIndex((child, index) => {
        if (
          React.isValidElement(child) &&
          (ReactElements.elementType(child) === JsValue.toUnknown(ItemView.make) ||
            ReactElements.elementType(child) === JsValue.toUnknown(ContainerItemView.make))
        ) {
          <React.Fragment key={Int.toString(index)}>
            {index > 0
              ? <NativeView
                  style={Style.Array([Ui.borderB, Style.Object(theme.atoms.border_contrast_low)])}
                />
              : React.null}
            {React.cloneElement(
              child,
              (
                {
                  style: Style.Object(
                    dict{
                      "borderRadius": JsValue.toUnknown(0.),
                      "borderWidth": JsValue.toUnknown(0.),
                    },
                  ),
                }: cloneProps
              ),
            )}
          </React.Fragment>
        } else {
          React.null
        }
      })
      ->React.array}
    </NativeView>
  }
}

module DividerView = {
  type props = {}

  @react.componentWithProps
  let make = (_: props) => React.null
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
