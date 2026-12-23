module U = SearchAutocompleteInputUi

type props = U.props

// Native renders inline results elsewhere. Omit only the web-owned props.
let \"SearchAutocompleteInput" = React.component((props: props) => {
  // Native destructuring still reads the excluded properties once.
  props->Bindings.JsObject.getOwnValue(Bindings.JsObject.String("fixedParams"))->ignore
  props->Bindings.JsObject.getOwnValue(Bindings.JsObject.String("onSelectProfile"))->ignore
  props->Bindings.JsObject.getOwnValue(Bindings.JsObject.String("onSelectSearch"))->ignore
  React.jsx(
    U.searchInput,
    Bindings.JsObject.omitOwnEnumerable(
      props,
      ["fixedParams", "onSelectProfile", "onSelectSearch"],
    ),
  )
})
