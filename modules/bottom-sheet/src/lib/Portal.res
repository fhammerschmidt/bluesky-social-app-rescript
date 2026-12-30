type childrenProps = {children?: React.element}
type outletProps = {}

type group = {
  @as("Provider") provider: React.component<childrenProps>,
  @as("Outlet") outlet: React.component<outletProps>,
  @as("Portal") portal: React.component<childrenProps>,
}

type context = {
  outlet: React.element,
  append: (string, React.element) => unit,
  remove: string => unit,
}

let createPortalGroup = () => {
  let context = React.createContext({outlet: React.null, append: (_, _) => (), remove: _ => ()})
  Bindings.ReactState.setContextDisplayName(context, "BottomSheetPortalContext")

  module ContextProvider = {
    let make = React.Context.provider(context)
  }
  module GroupProvider = {
    @react.componentWithProps
    let make = ({?children}: childrenProps) => {
      let components = React.useRef(dict{})
      let (outlet, setter) = Bindings.ReactState.useDataDispatchState(React.null)
      let setOutlet = Bindings.ReactState.dispatchValue(setter)
      let append = React.useCallback0((id, component) => {
        if !(components.current->Dict.get(id)->Option.mapOr(false, Bindings.JsValue.isTruthy)) {
          components.current->Dict.set(id, <React.Fragment key=id>{component}</React.Fragment>)
          setOutlet(<>{React.array(components.current->Bindings.JsObject.values)}</>)
        }
      })
      let remove = React.useCallback0(id => {
        // Unlike the app's general portal, a removed sheet loses its insertion slot.
        components.current->Dict.delete(id)
        setOutlet(<>{React.array(components.current->Bindings.JsObject.values)}</>)
      })
      let value = React.useMemo3(() => {outlet, append, remove}, (outlet, append, remove))
      <ContextProvider value>
        {children->Option.getOr(Bindings.ReactElements.undefined)}
      </ContextProvider>
    }
  }
  module GroupOutlet = {
    @react.componentWithProps
    let make = (_: outletProps) => React.useContext(context).outlet
  }
  module GroupPortal = {
    @react.componentWithProps
    let make = ({?children}: childrenProps) => {
      let {append, remove} = React.useContext(context)
      let id = React.useId()
      React.useEffect4(() => {
        append(id, children->Option.getOr(Bindings.ReactElements.undefined))
        Some(() => remove(id))
      }, (id, children, append, remove))
      React.null
    }
  }
  {provider: GroupProvider.make, outlet: GroupOutlet.make, portal: GroupPortal.make}
}

let createPortalGroup_INTERNAL = createPortalGroup
