open ThreadQueryModel
open ThreadQueryViews

type branch = {start: float, end: float, length: float}

type buildInput = {
  threadItems: array<row>,
  otherThreadItems: array<row>,
  serverOtherThreadItems: array<row>,
  isLoading: bool,
  hasSession: bool,
  otherItemsVisible: bool,
  hasOtherThreadItems: bool,
  showOtherItems: unit => unit,
}

type assemblyMode = PlaceholderRows | RegularRows

type rowsInput = {
  threadItems: array<row>,
  otherThreadItems: array<row>,
  serverOtherThreadItems: array<row>,
  mode: assemblyMode,
  hasSession: bool,
  otherItemsVisible: bool,
  hasOtherThreadItems: bool,
  showOtherItems: unit => unit,
}

let buildRows: rowsInput => array<row>

let getBranch: (array<apiItem>, float, float) => branch
let buildThread: buildInput => array<row>
