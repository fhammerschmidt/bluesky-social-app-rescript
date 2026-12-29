module Types = InlineMenuTypes
module Context = InlineMenuContext
module Sections = InlineMenuSections
let useMenuControl = Menu.useMenuControl
@get external nativeMenusEnable: PostUi.features => string = "NativeMenusEnable"
@get external ownPress: React.element => {onPress?: unit => unit} = "props"
@get external textProps: React.element => Types.itemTextProps = "props"
@get external iconProps: React.element => Types.itemIconProps = "props"
@get external radioProps: React.element => Types.itemRadioProps = "props"
// InlineMenu accepts a no-event callback. Keep the same fallback component
// and original callback, rather than wrapping it to discard a press event.
@module("#/components/Menu") external fallbackItem: React.component<Types.itemProps> = "Item"

module NativeTrigger = {
  @react.componentWithProps
  let make = ({children, label, ?role, ?hint}: Types.triggerProps) => {
    let (control, setTriggerOnPress) = Context.useNativeMenuContext()
    let triggerRef = React.useRef(Nullable.null)
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let {
      state: pressed,
      onIn: onPressIn,
      onOut: onPressOut,
    } = UseInteractionState.useInteractionState()
    let trigger = children(
      MenuTypes.Native({
        control,
        state: {hovered: false, focused, pressed},
        props: {
          ref: ReactRef.Object(triggerRef),
          onPress: _ => {
            if AppEnv.isAndroid {
              DialogTypes.openControl(control)
            }
          },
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
    let ownOnPress = React.isValidElement(trigger) ? ownPress(trigger).onPress : None
    React.useEffectOnEveryRender(() => {
      if AppEnv.isIos {
        setTriggerOnPress(ownOnPress)
      }
      None
    })
    trigger
  }
}

module TriggerView = {
  @react.componentWithProps
  let make = (props: Types.triggerProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => React.jsx(Menu.TriggerView.make, props)
    | Native(_) => React.jsx(NativeTrigger.make, props)
    }
}

module ItemTextView = {
  @react.componentWithProps
  let make = ({children}: Types.itemTextProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => <Menu.ItemTextView>{React.string(children)}</Menu.ItemTextView>
    | Native(_) => React.null
    }
}

module ItemIconView = {
  @react.componentWithProps
  let make = ({icon}: Types.itemIconProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => <Menu.ItemIconView icon />
    | Native(_) => React.null
    }
}

module ItemRadioView = {
  @react.componentWithProps
  let make = ({selected}: Types.itemRadioProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => <Menu.ItemRadioView selected />
    | Native(_) => React.null
    }
}

module LabelTextView = {
  @react.componentWithProps
  let make = ({children}: Types.labelProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => <Menu.LabelTextView>{React.string(children)}</Menu.LabelTextView>
    | Native(_) => React.null
    }
}

module DividerView = {
  type props = {}

  @react.componentWithProps
  let make = (_: props) => React.null
}

module ItemView = {
  @react.componentWithProps
  let make = (props: Types.itemProps) =>
    switch Context.useInlineMenuContext() {
    | Sheet => React.jsx(fallbackItem, props)
    | Native(_) =>
      let {?children, label, onPress, ?destructive, ?disabled, ?testID} = props
      let title = ref("")
      let iconGlyph = ref(None)
      let selected = ref(None)
      for child of Array.asIterable(ReactElements.flattenChildren(children)) {
        if Sections.isPart(child, ItemTextView.make) {
          title := title.contents ++ textProps(child).children
        } else if Sections.isPart(child, ItemIconView.make) {
          if Option.isNone(iconGlyph.contents) {
            iconGlyph := TEMPLATE.glyph(iconProps(child).icon)
          }
        } else if Sections.isPart(child, ItemRadioView.make) {
          selected := Some(radioProps(child).selected)
        }
      }
      <InlineMenuNative.ItemView
        title={title.contents === "" ? label : title.contents}
        glyph=?iconGlyph.contents
        selected=?selected.contents
        destructive={destructive->Option.getOr(false)}
        disabled={disabled->Option.getOr(false)}
        ?testID
        onPress
      />
    }
}

module OuterView = {
  @react.componentWithProps
  let make = ({?children, ?style, ?showCancel, ?popover, ?onCloseAutoFocus}: Types.outerProps) => {
    let context = Context.useInlineMenuContext()
    let sections = Sections.getSections(
      children,
      ~labelText=LabelTextView.make,
      ~divider=DividerView.make,
    )
    switch context {
    | Sheet =>
      <Sections.MenuOuter
        sections item=ItemView.make ?style ?showCancel ?popover ?onCloseAutoFocus
      />
    | Native(_) =>
      let starts = []
      let count = ref(0)
      for section of Array.asIterable(sections) {
        starts->Array.push(count.contents)
        count := count.contents + section.items->Array.length
      }
      sections
      ->Array.mapWithIndex((section, index) =>
        <InlineMenuNative.SectionView key=section.key title=?section.title divider={index > 0}>
          {section.items
          ->Array.mapWithIndex((item, itemIndex) =>
            <Context.ItemPositionProvider
              key={Sections.keyOr(item, itemIndex)}
              value={{
                ExpoComposeMenu.index: starts->Array.getUnsafe(index) + itemIndex,
                count: count.contents,
              }}
            >
              {item}
            </Context.ItemPositionProvider>
          )
          ->React.array}
        </InlineMenuNative.SectionView>
      )
      ->React.array
    }
  }
}

type parts = {trigger: React.element, outer: React.element, rest: array<React.element>}

let getParts = children => {
  let trigger = ref(None)
  let outer = ref(None)
  let rest = []
  for child of Array.asIterable(ReactElements.flattenChildren(children)) {
    if Option.isNone(trigger.contents) && Sections.isPart(child, TriggerView.make) {
      trigger := Some(child)
    } else if Option.isNone(outer.contents) && Sections.isPart(child, OuterView.make) {
      outer := Some(child)
    } else {
      rest->Array.push(child)
    }
  }
  switch (trigger.contents, outer.contents) {
  | (Some(trigger), Some(outer)) => Some({trigger, outer, rest})
  | _ =>
    if AppEnv.isDev {
      JsValue.consoleWarn(
        "InlineMenu.Root needs InlineMenu.Trigger and InlineMenu.Outer as direct children. Falling back to a bottom sheet.",
      )
    }
    None
  }
}

module RootView = {
  @react.componentWithProps
  let make = ({?children, ?control}: Types.rootProps) => {
    let features = PostUi.useAnalytics()->PostUi.features
    let defaultControl = Dialog.useDialogControl()
    let triggerOnPress = React.useRef(None)
    let onOpen = React.useCallback0(() => triggerOnPress.current->Option.forEach(f => f()))
    let parts = PostUi.enabled(features, nativeMenusEnable(features)) ? getParts(children) : None
    switch parts {
    | None =>
      <Menu.RootView ?control>
        <Context.Provider value=Context.Sheet>{MenuTypes.children(children)}</Context.Provider>
      </Menu.RootView>
    | Some({trigger, outer, rest}) =>
      let control = control->Option.getOr(defaultControl)
      <Context.Provider
        value={Context.Native({
          control,
          setTriggerOnPress: onPress => triggerOnPress.current = onPress,
        })}
      >
        <InlineMenuNative.RootView control trigger onOpen>{outer}</InlineMenuNative.RootView>
        {React.array(rest)}
      </Context.Provider>
    }
  }
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"Outer" = OuterView.make
let \"Item" = ItemView.make
let \"ItemText" = ItemTextView.make
let \"ItemIcon" = ItemIconView.make
let \"ItemRadio" = ItemRadioView.make
let \"LabelText" = LabelTextView.make
let \"Divider" = DividerView.make
