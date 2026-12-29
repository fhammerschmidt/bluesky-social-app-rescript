module Navigation = ReactNavigation

module Results = {
  @react.component
  let make = (~query, ~sift, ~onSelect, ~onDismiss) =>
    switch SearchAutocompleteInputUi.useSearchAutocomplete(query) {
    | items if JsValue.isTruthy(items) && Array.length(items) > 0 =>
      <SearchAutocompleteInputUi.Dropdown sift data=items onSelect onDismiss />
    | _ => React.null
    }
}

@react.component
let make = () => {
  let navigation = Navigation.useNavigation()
  let (active, setActive) = ReactState.useBoolState(false)
  let (query, setQuery) = React.useState(() => "")
  let inputRef = React.useRef(Nullable.null)
  let sift = Sift.useSift({offset: RescriptUi.padding(RescriptUi.pSm), placement: #bottom})
  let clear = () => {
    setQuery(_ => "")
    setActive(false)
  }
  let blur = () => inputRef.current->Nullable.toOption->Option.forEach(NativeTextInput.blur)
  let onSubmit = () =>
    if query !== "" {
      clear()
      blur()
      Navigation.dispatch(navigation, Navigation.stackPush("Search", Some({"q": query})))
    }
  let clearAndBlur = () => {
    clear()
    blur()
  }
  let onSelect = item =>
    switch item {
    | AutocompleteItemTypes.Tag(_) | Emoji(_) => ()
    | Profile({profile}) =>
      clearAndBlur()
      Navigation.navigateWithParams(
        navigation,
        "Profile",
        {"name": ProfileModeration.handle(profile)},
      )
    | Search({value}) =>
      clearAndBlur()
      Navigation.navigateWithParams(navigation, "Search", {"q": value})
    | Topic({value}) =>
      clearAndBlur()
      Navigation.navigateWithParams(navigation, "TopicFeed", {"value": value})
    }
  let {setAnchor} = Sift.refs(sift)
  let {ref, role, ariaControls, ariaExpanded, ariaAutocomplete} = Sift.inputTarget(sift)
  <NativeView.AnchorLayout collapsable=false ref=setAnchor>
    <SearchInput.SiftAnchor
      hotkey=true
      value=query
      onFocus={() =>
        if query !== "" {
          setActive(true)
        }}
      onBlur={() => setActive(false)}
      onChangeText={text => {
        setQuery(_ => text)
        if !active {
          setActive(true)
        }
      }}
      onClearText=clear
      onSubmitEditing=onSubmit
      role
      ariaControls
      ariaExpanded
      ariaAutocomplete
      ref={ReactRef.Callback(ReactRefInterop.mergeRefs([ref, ReactRef.Object(inputRef)]))}
    />
    {active && query !== ""
      ? <Results query sift onSelect onDismiss={() => setActive(false)} />
      : ReactElements.falseNode}
  </NativeView.AnchorLayout>
}

let \"DesktopSearch" = make
