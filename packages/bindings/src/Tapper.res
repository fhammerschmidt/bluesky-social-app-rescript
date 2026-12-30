// The installed SDK uses the same native TextInput host on native and RN Web.
type facetDefinition

type facets = {
  mention: facetDefinition,
  tag: facetDefinition,
  url: facetDefinition,
  emoji?: facetDefinition,
}

@module("@bsky.app/tapper") external facets: facets = "facets"
type config = {facets: facets, initialText: string}

type range = {start: int, end: int}
type facet = {@as("type") kind: string, raw: string, value: string, range: range}
type replaceOptions = {noTrailingSpace?: bool}
type activeFacet = {...facet}
@send external replace: (activeFacet, string, ~options: replaceOptions=?) => unit = "replace"

@tag("type")
type node =
  | @as("text") Text({id: int, raw: string, value: string, start: int, end: int, committed?: bool})
  | @as("trigger")
  Trigger({
      id: int,
      raw: string,
      value: string,
      start: int,
      end: int,
      committed?: bool,
      facetType: string,
    })
  | @as("facet")
  Facet({
      id: int,
      raw: string,
      value: string,
      start: int,
      end: int,
      committed?: bool,
      facetType: string,
    })

type snapshot = {
  text: string,
  selection: range,
  nodes: array<node>,
  activeFacet: Null.t<activeFacet>,
}

type input = {element: Nullable.t<NativeTextInput.target>, focus: unit => unit, blur: unit => unit}
type selectionEvent = {nativeEvent: {selection: range}}

type inputProps = {
  ref: ReactRef.t<NativeTextInput.target>,
  value: option<string>,
  onChangeText: string => unit,
  onSelectionChange: selectionEvent => unit,
}

type registration

type t = {
  state: snapshot,
  on: registration,
  insert: string => unit,
  input: input,
  inputProps: inputProps,
}

@module("@bsky.app/tapper") external useTapper: config => t = "useTapper"

@send
external onActiveFacet: (t, @as("activeFacet") _, Null.t<activeFacet> => unit) => unit => unit =
  "on"

@send external onFacetCommitted: (t, @as("facetCommitted") _, facet => unit) => unit => unit = "on"
@send external onAfterInsert: (t, @as("afterInsert") _, facet => unit) => unit => unit = "on"
