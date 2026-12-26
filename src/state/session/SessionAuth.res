// The session helper invokes a callback only for an authenticated viewer.
// Its callback result is intentionally unconstrained, because callers may
// start native promises without changing their identity or timing.
@module("#/state/session")
external useRequireAuth: unit => (unit => 'a) => unknown = "useRequireAuth"
