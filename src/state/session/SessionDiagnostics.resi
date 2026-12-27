type phase = [#initialization | #active]
type context = {phase: phase, matchesCurrentSnapshot?: bool, matchesPersistedSnapshot?: bool}
type scopeIdentity
type diagnostics = {fetch: Fetch.requestFn, bind: scopeIdentity => unit}
let createSessionDiagnostics: Fetch.requestFn => diagnostics
let reportSessionFailure: (scopeIdentity, context) => unit
let getIdentity: diagnostics => scopeIdentity
