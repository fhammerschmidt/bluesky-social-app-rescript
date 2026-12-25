type metadata = {mutable videoTimestampSeconds?: float}
type metadataRef = React.ref<metadata>
let context: React.Context.t<Null.t<metadataRef>> = React.createContext(Null.null)
Bindings.ReactState.setContextDisplayName(context, "ReportDialogMetadataContext")

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children: option<React.element>}

// Keep the mutable report metadata scoped to the current subject without
// rerendering it on each video tick.
let \"Provider" = React.component(({children}: props) => {
  let metadata = React.useRef(({}: metadata))
  <ContextProvider value={Null.Value(metadata)}>
    {children->Option.getOr(Bindings.ReactElements.undefined)}
  </ContextProvider>
})

let useReportDialogMetadataContext = () => React.useContext(context)
