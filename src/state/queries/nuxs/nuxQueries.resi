type nux = NuxUtil.appNux
type status = [#ready | #error | #loading]
type state = {nuxs: Nullable.t<array<nux>>, status: status}
type single = {nux: Nullable.t<nux>, status: status}

let \"Nux": dict<string>
let saveNuxMutationKey: array<string>
let useNuxs: unit => state
let useNux: string => single
let useSaveNux: unit => ReactQuery.variableMutationResult<nux, unit>
let useResetNuxs: unit => ReactQuery.variableMutationResult<array<string>, unit>
