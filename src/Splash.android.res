type props = {isReady: bool, children?: React.element}

@react.componentWithProps
let make = ({isReady, ?children}: props) => {
  React.useEffect1(() => {
    if isReady {
      ExpoSplashScreen.hideAsync()->ignore
    }
    None
  }, [isReady])
  if isReady {
    children->Option.getOr(ReactElements.undefined)
  } else {
    ReactElements.undefined
  }
}

let \"Splash" = make
