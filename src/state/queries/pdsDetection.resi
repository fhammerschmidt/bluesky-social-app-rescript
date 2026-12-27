type resolved = {did: string, pdsUrl: Null.t<string>}
let \"RQKEY": string => array<string>
let resolvePdsForIdentifier: string => promise<Null.t<resolved>>

@tag("status")
type state =
  | @as("idle") Idle({})
  | @as("email") Email({})
  | @as("detecting") Detecting({})
  | @as("detected") Detected({pdsUrl: string})
  | @as("unresolved") Unresolved({})
  | @as("error") Error({})
  | @as("overridden") Overridden({pdsUrl: string})

type props = {identifier: string, defaultService?: string}
type serviceResult = {service: string, did: Null.t<string>}

type hostingProvider = {
  state: state,
  service: string,
  override: string => unit,
  clearOverride: unit => unit,
  resolveService: string => promise<serviceResult>,
}

let useHostingProvider: props => hostingProvider
