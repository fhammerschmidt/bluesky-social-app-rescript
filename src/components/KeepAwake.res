module Inner = {
  @react.component
  let make = () => {
    let id = React.useId()
    // A unique ID keeps one unmount from disabling another active screen.
    ExpoKeepAwake.useKeepAwake(id)
    React.null
  }
}

type props = {enabled?: bool}

let \"KeepAwake" = React.component((props: props) => {
  let enabled = props.enabled
  let isFocused = ReactNavigation.useIsFocused()
  enabled->Option.getOr(true) && isFocused ? <Inner /> : React.null
})

let make = \"KeepAwake"
