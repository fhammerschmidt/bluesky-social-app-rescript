/** The ref itself remains stable; only its committed value changes. */
let useNonReactiveObject = value => {
  let ref = React.useRef(value)
  React.useInsertionEffect1(() => {
    ref.current = value
    None
  }, [value])
  ref
}
