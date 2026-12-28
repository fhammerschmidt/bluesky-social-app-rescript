let suppressHoverContext = React.createContext((_suppressed: bool) => ())
let \"SuppressHoverContext" = suppressHoverContext
let useSuppressHover = () => React.useContext(suppressHoverContext)

type hoverProps = {onPointerEnter: unit => unit, onPointerLeave: unit => unit}
type state = {hover: bool, setSuppressed: bool => unit, hoverProps: hoverProps}

let useRowHover = () => {
  let (hovered, setHovered) = ReactState.useBoolState(false)
  let (suppressed, setSuppressed) = ReactState.useBoolState(false)
  {
    hover: hovered && !suppressed,
    setSuppressed,
    hoverProps: {
      onPointerEnter: () => setHovered(true),
      // A hovered nested control may have unmounted before the pointer leaves.
      onPointerLeave: () => {
        setHovered(false)
        setSuppressed(false)
      },
    },
  }
}
