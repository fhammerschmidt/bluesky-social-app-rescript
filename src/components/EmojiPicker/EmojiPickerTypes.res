type focusable = {focus: unit => unit}
type focusRefObject = {current: Nullable.t<focusable>}

@unboxed
type focusRef =
  | Ref(focusRefObject)
  | Getter(unit => Nullable.t<focusable>)

type rootProps = {
  children: React.element,
  control?: DialogTypes.control,
  onEmojiSelect?: EmojiMart.selected => unit,
  preloadOnMount?: bool,
  nextFocusRef?: focusRef,
}

type pickerProps = {keepOpenWhenShiftHeld?: bool}
