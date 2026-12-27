// DOM iframe objects and their window. Reading a cross-origin location can
// throw; callers decide where to catch it.
type t
type frameWindow
@val @scope("document") external getById: string => Nullable.t<t> = "getElementById"
@get external contentWindow: t => Nullable.t<frameWindow> = "contentWindow"
@get external location: frameWindow => BrowserLocation.location = "location"
