// Opaque ATProto-branded strings; reading them as a plain string is safe.
type cidString
type uriString
external cidToString: cidString => string = "%identity"
external uriToString: uriString => string = "%identity"
