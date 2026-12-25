module U = SearchAutocompleteInputUi

type props = U.props

// Native renders inline results elsewhere. Omit only the web-owned props.
let \"SearchAutocompleteInput" = React.component((props: props) => {
  // Native destructuring still reads the excluded properties once.
  props->JsObject.getOwnValue(JsObject.String("fixedParams"))->ignore
  props->JsObject.getOwnValue(JsObject.String("onSelectProfile"))->ignore
  props->JsObject.getOwnValue(JsObject.String("onSelectSearch"))->ignore
  React.jsx(
    U.searchInput,
    JsObject.omitOwnEnumerable(props, ["fixedParams", "onSelectProfile", "onSelectSearch"]),
  )
})
