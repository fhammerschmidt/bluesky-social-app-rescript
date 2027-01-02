module Native = NativeView
module Item = AutocompleteItemTypes

type props = SearchAutocompleteInputUi.props

// Web: floating Sift results anchored to the search input.
@react.componentWithProps
let make = (
  {
    ?fixedParams,
    ?onSelectProfile,
    ?onSelectSearch,
    ?value,
    ?onFocus,
    ?onBlur,
    ?onChangeText,
    ref: ?inputRefProp,
  } as props: props,
) => {
  let fixedParams = fixedParams->Option.getOr(false)
  let value = value->Option.getOr("")
  let inputRefProp = inputRefProp->Option.getOr(ReactRef.Undefined)
  let rest =
    props->JsObject.omitOwnEnumerable([
      "fixedParams",
      "onSelectProfile",
      "onSelectSearch",
      "value",
      "onFocus",
      "onBlur",
      "onChangeText",
      "ref",
    ])

  let navigation = ReactNavigation.useNavigation()
  let (focused, setFocused) = ReactState.useBoolState(false)
  // Escape dismisses without blurring; a keystroke or refocus reopens.
  let (dismissed, setDismissed) = ReactState.useBoolState(false)
  let inputRef = React.useRef(Nullable.null)
  let sift = Sift.useSift({
    offset: RescriptUi.padding(RescriptUi.pSm),
    placement: #bottom,
  })
  let active = focused && !dismissed
  let items = TopicAutocomplete.useSearchAutocomplete(active && !fixedParams ? value : "")
  let showDropdown = active && !fixedParams && value->String.length > 0 && items->Array.length > 0

  let onSelect = item => {
    switch item {
    | Item.Profile({profile}) =>
      let position =
        items
        ->Array.filter(i =>
          switch i {
          | Item.Profile(_) => true
          | _ => false
          }
        )
        ->Array.indexOf(item)
      onSelectProfile->Option.forEach(f => f(profile, position))
    | Item.Search({value}) => onSelectSearch->Option.forEach(f => f(value))
    | Item.Topic({value}) => navigation->CommonRoute.navigate(TopicFeed({params: {value: value}}))
    | _ => ()
    }
    switch inputRef.current {
    | Nullable.Value(target) => target->NativeTextInput.blur
    | _ => ()
    }
  }

  let {setAnchor} = sift->Sift.refs
  let targetProps = sift->Sift.targetProps
  let inputAnchorRef = targetProps->SearchAutocompleteInputUi.anchorRef
  let comboboxProps = targetProps->JsObject.omitOwnEnumerable(["ref"])
  <Native.AnchorLayout
    collapsable=false ref=setAnchor onLayout={() => sift->Sift.updatePosition->ignore}
  >
    <SearchInput
      {...SearchAutocompleteInputUi.forwardedSearchProps(
        dict{
          ...rest,
          ...comboboxProps,
          "ref": JsValue.toUnknown(
            ReactRefInterop.mergeRefs([inputRefProp, inputAnchorRef, ReactRef.Object(inputRef)]),
          ),
          "value": JsValue.toUnknown(value),
          "onChangeText": JsValue.toUnknown(text => {
            setDismissed(false)
            onChangeText->Option.forEach(f => f(text))
          }),
          "onFocus": JsValue.toUnknown(e => {
            setDismissed(false)
            setFocused(true)
            onFocus->Option.forEach(f => f(e))
          }),
          "onBlur": JsValue.toUnknown(e => {
            setFocused(false)
            onBlur->Option.forEach(f => f(e))
          }),
        },
      )}
    />
    {showDropdown
      ? <Autocomplete
          sift data=items onSelect onDismiss={() => setDismissed(true)} fullWidth=true
        />
      : React.null}
  </Native.AnchorLayout>
}

let \"SearchAutocompleteInput" = make
