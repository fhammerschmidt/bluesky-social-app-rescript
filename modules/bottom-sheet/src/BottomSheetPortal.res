type emptyProps = {}
type props = {children: React.element}
// The existing class receives this exact context object; its pre-provider
// placeholder is the original empty object, not a component invocation.
external emptyPortal: emptyProps => React.component<Portal.childrenProps> = "%identity"

let context = React.createContext(emptyPortal({}))
Bindings.ReactState.setContextDisplayName(context, "BottomSheetPortalContext")
let \"Context" = context
let useBottomSheetPortal_INTERNAL = () => React.useContext(context)

module ContextProvider = {
  let make = React.Context.provider(context)
}

module PortalProvider = {
  @react.componentWithProps
  let make = ({children}: props) => {
    let portal = React.useMemo0(Portal.createPortalGroup)
    let groupChildren = React.array([children, React.jsx(portal.outlet, {})])
    <ContextProvider value={portal.portal}>
      {React.jsxs(portal.provider, {children: groupChildren})}
    </ContextProvider>
  }
}

let defaultPortal = Portal.createPortalGroup()
let \"BottomSheetOutlet" = defaultPortal.outlet
let \"BottomSheetPortalProvider" = PortalProvider.make

@react.componentWithProps
let make = ({children}: props) =>
  <ContextProvider value={defaultPortal.portal}>
    {React.jsx(defaultPortal.provider, {children: children})}
  </ContextProvider>

let \"BottomSheetProvider" = make
