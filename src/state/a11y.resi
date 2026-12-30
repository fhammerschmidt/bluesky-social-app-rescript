type state = {reduceMotionEnabled: bool, screenReaderEnabled: bool}
type props = {children?: React.element}
let useA11y: unit => state
let make: React.component<props>
let \"Provider": React.component<props>
