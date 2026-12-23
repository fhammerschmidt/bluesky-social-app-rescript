module U = SearchAutocompleteInputUi
module Sift = Bindings.Sift
module Native = Bindings.NativeView
module Input = Bindings.NativeTextInput
module Ref = Bindings.ReactRef
module V = Bindings.JsValue
module O = Bindings.JsObject
module Item = AutocompleteItemTypes

type props = U.props

// Web: floating Sift results anchored to the search input.
let \"SearchAutocompleteInput" = React.component((props: props) => {
  let fixedParams = props->U.fixedParams->Option.getOr(false)
  let onSelectProfile = props->U.onSelectProfile
  let onSelectSearch = props->U.onSelectSearch
  let value = props->U.value->Option.getOr("")
  let onFocus = props->U.onFocus
  let onBlur = props->U.onBlur
  let onChangeText = props->U.onChangeText
  let inputRefProp = props->U.inputRef
  let rest =
    props->O.omitOwnEnumerable([
      "fixedParams",
      "onSelectProfile",
      "onSelectSearch",
      "value",
      "onFocus",
      "onBlur",
      "onChangeText",
      "ref",
    ])

  let navigation = U.useNavigation()
  let (focused, setFocused) = Bindings.ReactState.useBoolState(false)
  // Escape dismisses without blurring; a keystroke or refocus reopens.
  let (dismissed, setDismissed) = Bindings.ReactState.useBoolState(false)
  let inputRef = React.useRef(Nullable.null)
  let sift = Sift.useSift({offset: U.pSm->AdvancedSearchAutocompleteUi.padding, placement: #bottom})
  let active = focused && !dismissed
  let items = U.useSearchAutocomplete(active && !fixedParams ? value : "")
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
    | Item.Topic({value}) => navigation->U.navigateTopic(#TopicFeed, {value: value})
    | _ => ()
    }
    switch inputRef.current {
    | Nullable.Value(target) => target->Input.blur
    | _ => ()
    }
  }

  let {setAnchor} = sift->Sift.refs
  let targetProps = sift->Sift.targetProps
  let inputAnchorRef = targetProps->U.anchorRef
  let comboboxProps = targetProps->O.omitOwnEnumerable(["ref"])
  <Native.AnchorLayout
    collapsable=false ref=setAnchor onLayout={() => sift->Sift.updatePosition->ignore}
  >
    {React.jsx(
      U.searchInput,
      dict{
        ...rest,
        ...comboboxProps,
        "ref": V.toUnknown(
          ReactRefInterop.mergeRefs([inputRefProp, inputAnchorRef, Ref.Object(inputRef)]),
        ),
        "value": V.toUnknown(value),
        "onChangeText": V.toUnknown(text => {
          setDismissed(false)
          onChangeText->Option.forEach(f => f(text))
        }),
        "onFocus": V.toUnknown(e => {
          setDismissed(false)
          setFocused(true)
          onFocus->Option.forEach(f => f(e))
        }),
        "onBlur": V.toUnknown(e => {
          setFocused(false)
          onBlur->Option.forEach(f => f(e))
        }),
      },
    )}
    {showDropdown
      ? <U.Dropdown sift data=items onSelect onDismiss={() => setDismissed(true)} fullWidth=true />
      : React.null}
  </Native.AnchorLayout>
})
