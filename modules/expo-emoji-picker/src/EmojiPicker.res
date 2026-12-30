@react.componentWithProps
let make = ({?children, onEmojiSelected}: EmojiPickerTypes.props) =>
  // The original production React Compiler caches this child element on these two inputs.
  React.useMemo2(
    () => <EmojiPickerView onEmojiSelected={emoji => onEmojiSelected(emoji)} children=?children />,
    (onEmojiSelected, children),
  )

let default = make
