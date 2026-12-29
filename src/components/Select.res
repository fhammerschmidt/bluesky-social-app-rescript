module Style = NativeStyle
module Ui = RescriptUi
open SelectTypes

type context = {
  control: DialogTypes.control,
  value: option<string>,
  onValueChange: option<string => unit>,
  disabled: option<bool>,
}

let context: React.Context.t<Nullable.t<context>> = React.createContext(Nullable.null)
ReactState.setContextDisplayName(context, "SelectContext")

module Provider = {
  let make = React.Context.provider(context)
}

let useSelectContext = () =>
  switch React.useContext(context) {
  | Nullable.Value(ctx) => ctx
  | _ => JsExn.throw(JsError.make("Select components must must be used within a Select.Root"))
  }

// The generic Content and ValueText communicate through a shared JS context.
// The caller chooses the item type for both. Keep erasure private to this boundary.
type selectedItem
external storeItem: 'item => selectedItem = "%identity"
external readItem: selectedItem => 'item = "%identity"

let valueTextContext: React.Context.t<(
  option<selectedItem>,
  ReactState.dispatcher<option<selectedItem>>,
)> = React.createContext((None, ReactState.asDispatcher(_ => ())))

ReactState.setContextDisplayName(valueTextContext, "ValueTextContext")

module ValueProvider = {
  let make = React.Context.provider(valueTextContext)
}

module RootView = {
  @react.componentWithProps
  let make = ({?children, ?value, ?onValueChange, ?disabled}: root) => {
    let control = Dialog.useDialogControl()
    let valueText = ReactState.useOptionalDispatchState()
    let ctx = React.useMemo4(
      () => {control, value, onValueChange, disabled},
      (control, value, onValueChange, disabled),
    )
    <Provider value={Nullable.make(ctx)}>
      <ValueProvider value=valueText>
        {children->Option.getOr(ReactElements.undefined)}
      </ValueProvider>
    </Provider>
  }
}

module TriggerView = {
  @react.componentWithProps
  let make = ({children, ?hitSlop, label}: trigger) => {
    let {control} = useSelectContext()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let {
      state: pressed,
      onIn: onPressIn,
      onOut: onPressOut,
    } = UseInteractionState.useInteractionState()
    ReactElements.RenderChild.fold(
      children,
      ~renderer=render =>
        render(
          Native({
            control,
            state: {hovered: false, focused, pressed},
            props: {
              onPress: control.open_,
              onFocus,
              onBlur,
              onPressIn,
              onPressOut,
              accessibilityLabel: label,
            },
          }),
        ),
      ~node=child => {
        let hitSlop = switch hitSlop->Option.flatMap(Null.toOption) {
        | Some(NativeEvents.Pixels(pixels)) =>
          Some(NativeEvents.Insets({top: pixels, right: pixels, bottom: pixels, left: pixels}))
        | Some(NativeEvents.Insets(_) as insets) => Some(insets)
        | None => None
        }
        <Button
          ?hitSlop
          label
          onPress={DialogTypes.openFromGesture(control)}
          style={Style.Array([Ui.flex1, Ui.justifyBetween, Ui.plLg, Ui.prMd])}
          color=#secondary
          size=#large
          shape=#rectangular
        >
          <>{child}</>
        </Button>
      },
    )
  }
}

module ValueTextView = {
  @react.componentWithProps
  let make = ({?placeholder, ?children, ?style}: value<'item>) => {
    let (selected, _) = React.useContext(valueTextContext)
    let theme = Ui.useTheme()
    let text = switch selected {
    | Some(item) if JsValue.isTruthy(JsValue.toUnknown(item)) =>
      (children->Option.getOr(defaultLabel))(readItem(item))
    | _ => ReactElements.undefined
    }
    let text = JsValue.isTruthy(JsValue.toUnknown(text))
      ? text
      : placeholder->Option.mapOr(ReactElements.undefined, React.string)
    <Button.Text
      style={Style.Array([Style.Object(theme.atoms.text), Ui.fontNormal, styleOrUndefined(style)])}
      emoji=true
    >
      {text}
    </Button.Text>
  }
}

module IconView = {
  @react.componentWithProps
  let make = (_: icon) =>
    <Button.Icon icon={SvgIconChevron.\"ChevronTopBottom_Stroke2_Corner0_Rounded"} />
}

// Native FlatList passes an unused index in addition to the item. Preserve
// the caller’s original extractor identity.
external listKeyExtractor: ('a => string) => ('a, int) => string = "%identity"

module ContentInner = {
  type props<'a> = {
    label: option<string>,
    items: array<'a>,
    renderItem: ('a, int, Nullable.t<string>) => React.element,
    valueExtractor: 'a => string,
    ctx: context,
  }

  @react.componentWithProps
  let make = ({label, items, renderItem, valueExtractor, ctx}: props<'a>) => {
    let {translate} = Lingui.useLingui()
    let (headerHeight, setHeaderHeight) = ReactState.useFloatState(61.0)
    let render = React.useCallback2(
      ({item, index}: DialogContentTypes.item<'a>) =>
        renderItem(item, index, Nullable.fromOption(ctx.value)),
      (renderItem, ctx.value),
    )
    <Provider value={Nullable.make(ctx)}>
      <Dialog.HeaderView
        onLayout={(event: NativeEvents.sizeEvent) =>
          setHeaderHeight(event.nativeEvent["layout"].height)}
        style={Style.Array([
          Ui.absolute,
          Ui.top0,
          Ui.left0,
          Ui.right0,
          Ui.z10,
          Ui.pt3xl,
          Ui.pbSm,
          Ui.borderB0,
        ])}
      >
        <Dialog.HeaderTextView
          style={Style.Array([Ui.flex1, Ui.pxXl, Ui.textLeft, Ui.fontBold, Ui.text2xl])}
        >
          {React.string(
            switch label {
            | Some(label) => label
            | None => translate(Lingui.msgTag`Select an option`)
            },
          )}
        </Dialog.HeaderTextView>
      </Dialog.HeaderView>
      <Dialog.HandleView />
      <Dialog.InnerFlatListView
        headerOffset=headerHeight
        data=items
        renderItem=render
        keyExtractor={listKeyExtractor(valueExtractor)}
      />
    </Provider>
  }
}

module ContentView = {
  @react.componentWithProps
  let make = ({?label, items, renderItem, ?valueExtractor}: content<'a>) => {
    let ctx = useSelectContext()
    let (_, setValue) = React.useContext(valueTextContext)
    let valueExtractor = valueExtractor->Option.getOr(defaultValueExtractor)
    React.useLayoutEffect4(() => {
      switch items->Array.find(item => Some(valueExtractor(item)) === ctx.value) {
      | Some(item) if JsValue.isTruthy(JsValue.toUnknown(item)) =>
        ReactState.dispatchValue(setValue)(Some(storeItem(item)))
      | _ => ()
      }
      None
    }, (items, ctx.value, valueExtractor, setValue))
    <Dialog.OuterView control=ctx.control nativeOptions={{fullHeight: true}}>
      <ContentInner label items renderItem valueExtractor ctx />
    </Dialog.OuterView>
  }
}

let itemContext: React.Context.t<itemContext> = React.createContext({
  selected: false,
  hovered: false,
  focused: false,
  pressed: false,
})

ReactState.setContextDisplayName(itemContext, "SelectItemContext")
let useItemContext = () => React.useContext(itemContext)

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

module ItemView = {
  @react.componentWithProps
  let make = ({children, value, label, ?style}: item) => {
    let theme = Ui.useTheme()
    let control = Dialog.useDialogContext()
    let {value: selected, onValueChange} = useSelectContext()
    <Button.Render
      role=#listitem
      label
      style={Style.Array([Ui.flex1])}
      onPress={_ => control.close(Some(() => onValueChange->Option.forEach(f => f(value))))}
      children={ReactElements.RenderChild.renderer(({hovered, focused, pressed}: Button.context) =>
        <ItemProvider value={{selected: Some(value) === selected, hovered, focused, pressed}}>
          <NativeView
            style={Style.Array([
              Ui.flex1,
              Ui.pxXl,
              whenStyle(focused || pressed, Style.Object(theme.atoms.bg_contrast_25)),
              Ui.flexRow,
              Ui.alignCenter,
              Ui.gapSm,
              Ui.pyMd,
              styleOrUndefined(style),
            ])}
          >
            {children}
          </NativeView>
        </ItemProvider>
      )}
    />
  }
}

module ItemTextView = {
  @react.componentWithProps
  let make = ({children, ?style, ?emoji}: itemText) => {
    let {selected} = useItemContext()
    <Typography
      style={Style.Array([
        Ui.textMd,
        whenStyle(selected, Ui.fontSemiBold),
        styleOrUndefined(style),
      ])}
      ?emoji
    >
      {children}
    </Typography>
  }
}

module BaseRadio = {
  let make = ToggleChoice.\"BaseRadio"
}

module ItemIndicatorView = {
  @react.componentWithProps
  let make = ({?icon}: itemIndicator) => {
    let {selected, focused, hovered} = useItemContext()
    switch icon {
    | Some(component) =>
      <NativeView style={Style.Object(dict{"width": JsValue.toUnknown(24)})}>
        {selected
          ? React.jsx(component, dict{"size": JsValue.toUnknown("md")})
          : ReactElements.falseNode}
      </NativeView>
    | None => <BaseRadio selected focused hovered isInvalid=false disabled=false />
    }
  }
}

module SeparatorView = {
  @react.componentWithProps
  let make = (_: empty) => {
    let theme = Ui.useTheme()
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Ui.borderB,
        Style.Object(theme.atoms.border_contrast_low),
        Ui.mxXl,
        Ui.myXs,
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
