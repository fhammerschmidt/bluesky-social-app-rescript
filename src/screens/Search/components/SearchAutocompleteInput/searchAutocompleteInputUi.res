type props = {
  ...SearchInputUi.props,
  fixedParams?: bool,
  onSelectProfile?: (ProfileModeration.view, int) => unit,
  onSelectSearch?: string => unit,
}

@get external anchorRef: dict<unknown> => ReactRef.t<NativeTextInput.target> = "ref"

// Object rest also retains foreign native/HTML input attributes and symbols
// not enumerated in the app-owned public component contract.
external forwardedSearchProps: dict<unknown> => SearchInputUi.props = "%identity"
