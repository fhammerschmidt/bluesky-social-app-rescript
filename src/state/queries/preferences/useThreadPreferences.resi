type sort = HeaderDropdown.sort
type view = HeaderDropdown.view

type result = {
  isLoaded: bool,
  isSaving: bool,
  sort: sort,
  setSort: string => unit,
  view: view,
  setView: view => unit,
}

type options = {save: Nullable.t<bool>}
type viewInput = {treeViewEnabled: bool}
let useThreadPreferences: option<options> => result
let normalizeSort: option<string> => sort
let normalizeView: viewInput => view
