type context = {
  onEmojiSelect: EmojiMart.selected => unit,
  nextFocusRef: option<EmojiPickerTypes.focusRef>,
}

let context = React.createContext((Null.null: Null.t<context>))

module ContextProvider = {
  let make = React.Context.provider(context)
}

let useEmojiPickerContext = () =>
  switch React.useContext(context) {
  | Null.Value(value) => value
  | Null =>
    JsExn.throw(
      JsError.make("EmojiPicker.Picker must be used within an EmojiPicker.Root component"),
    )
  }

module RootView = {
  @react.componentWithProps
  let make = (
    {
      children,
      ?control,
      ?onEmojiSelect,
      ?preloadOnMount,
      ?nextFocusRef,
    }: EmojiPickerTypes.rootProps,
  ) => {
    EmojiPreload.useWebPreloadEmoji(Some({immediate: preloadOnMount->Option.getOr(true)}))->ignore
    let value = React.useMemo2(() => {
      onEmojiSelect: emoji => {
        EventEmitter3.emit(TextInputWebEmitter.textInputWebEmitter, "emoji-inserted", emoji)->ignore
        let _ = onEmojiSelect->Option.forEach(callback => callback(emoji))
      },
      nextFocusRef,
    }, (onEmojiSelect, nextFocusRef))
    <ContextProvider value={Null.make(value)}>
      <Menu.RootView ?control>{children}</Menu.RootView>
    </ContextProvider>
  }
}

module TriggerView = {
  @react.componentWithProps
  let make = (props: MenuTypes.triggerProps) => <Menu.TriggerView {...props} />
}

module PickerView = {
  @react.componentWithProps
  let make = ({?keepOpenWhenShiftHeld}: EmojiPickerTypes.pickerProps) => {
    let keepOpenWhenShiftHeld = keepOpenWhenShiftHeld->Option.getOr(true)
    let {onEmojiSelect, nextFocusRef} = useEmojiPickerContext()
    let {control} = Menu.useMenuContext()
    let {reduceMotionEnabled} = A11y.useA11y()
    let isShiftDown = React.useRef(false)

    React.useEffect0(() => {
      let onKeyDown = (event: BrowserNavigation.keyboardEvent) => {
        if event.key == "Shift" {
          isShiftDown.current = true
        }
      }
      let onKeyUp = (event: BrowserNavigation.keyboardEvent) => {
        if event.key == "Shift" {
          isShiftDown.current = false
        }
      }
      BrowserNavigation.addWindowKeyboardCapture(#keydown, onKeyDown)
      BrowserNavigation.addWindowKeyboardCapture(#keyup, onKeyUp)
      Some(
        () => {
          BrowserNavigation.removeWindowKeyboardCapture(#keydown, onKeyDown)
          BrowserNavigation.removeWindowKeyboardCapture(#keyup, onKeyUp)
        },
      )
    })

    <RadixDropdownMenu.Portal>
      <RadixDropdownMenu.Content
        sideOffset=5.
        collisionPadding={{left: 5., right: 5., bottom: 5.}}
        className="dropdown-menu-transform-origin dropdown-menu-constrain-size"
        onCloseAutoFocus={event =>
          switch nextFocusRef {
          | Some(ref) =>
            let element = switch ref {
            | EmojiPickerTypes.Ref(ref) => ref.current
            | Getter(getElement) => getElement()
            }
            switch element {
            | Nullable.Value(element) =>
              NativeWeb.preventFocusDefault(event)
              element.focus()
            | _ => ()
            }
          | None => ()
          }}
      >
        <div
          onWheel={ReactEvent.Wheel.stopPropagation}
          style={RescriptUi.flattenCss([
            reduceMotionEnabled ? NativeStyle.False : RescriptUi.zoomFadeIn,
          ])}
        >
          <EmojiMart.Picker
            autoFocus=true
            onEmojiSelect={emoji => {
              onEmojiSelect(emoji)
              if !keepOpenWhenShiftHeld || !isShiftDown.current {
                DialogTypes.closeControl(control)
              }
            }}
          />
        </div>
      </RadixDropdownMenu.Content>
    </RadixDropdownMenu.Portal>
  }
}

let \"Root" = RootView.make
let \"Trigger" = TriggerView.make
let \"Picker" = PickerView.make
