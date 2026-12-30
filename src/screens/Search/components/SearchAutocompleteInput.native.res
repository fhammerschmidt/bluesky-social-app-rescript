type props = SearchAutocompleteInputUi.props

// Native renders inline results elsewhere. Omit only the web-owned props.
@react.componentWithProps
let make = (props: props) => {
  // Existing direct-call compatibility observes excluded field reads, before
  // forwarding the complete open native input properties.
  props->JsObject.getOwnValue(JsObject.String("fixedParams"))->ignore
  props->JsObject.getOwnValue(JsObject.String("onSelectProfile"))->ignore
  props->JsObject.getOwnValue(JsObject.String("onSelectSearch"))->ignore
  <SearchInput
    {...SearchAutocompleteInputUi.forwardedSearchProps(
      JsObject.omitOwnEnumerable(props, ["fixedParams", "onSelectProfile", "onSelectSearch"]),
    )}
  />
}

let \"SearchAutocompleteInput" = make
