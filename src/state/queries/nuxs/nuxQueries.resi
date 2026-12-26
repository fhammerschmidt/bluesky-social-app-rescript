type nux = NuxUtil.appNux

@tag("status")
type state =
  | @as("ready") Ready({nuxs: array<nux>})
  | @as("error") Error({nuxs: unit})
  | @as("loading") Loading({nuxs: unit})

@tag("status")
type single =
  | @as("ready") Resolved({nux: option<nux>})
  | @as("error") SingleError({nux: unit})
  | @as("loading") SingleLoading({nux: unit})

let \"Nux": dict<string>
let saveNuxMutationKey: array<string>
let useNuxs: unit => state
let useNux: string => single
let useSaveNux: unit => ReactQuery.variableMutationResult<nux, unit>
let useResetNuxs: unit => ReactQuery.variableMutationResult<array<string>, unit>
