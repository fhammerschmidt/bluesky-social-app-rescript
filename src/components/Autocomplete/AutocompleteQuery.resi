type input = {
  @as("type") kind: AutocompleteItemTypes.kind,
  query: string,
  limit?: float,
  showSearchFallback?: bool,
}

type result = {query: string, items: array<AutocompleteItemTypes.t>, isFetching: bool}
let useAutocomplete: input => result
