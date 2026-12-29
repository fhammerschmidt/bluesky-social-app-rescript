type topic = {
  key: string,
  @as("type") kind: [#topic],
  value: string,
  postCount: float,
  trending: bool,
  startsSection: bool,
  endsSection: bool,
}

let useTopicAutocomplete: string => array<topic>
let useSearchAutocomplete: string => array<AutocompleteItemTypes.t>
