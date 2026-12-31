type control = {isOpen: bool, @as("open") open_: unit => unit, close: unit => unit}
let useWelcomeModal: unit => control
