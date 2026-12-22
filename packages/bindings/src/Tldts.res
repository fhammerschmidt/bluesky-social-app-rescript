// Keep the caller's lazy-injected tldts object rather than importing eagerly.
type t
type options = {allowPrivateDomains: bool}

type result = {
  domain: Nullable.t<string>,
  subdomain: Nullable.t<string>,
  isIcann: Nullable.t<bool>,
  isPrivate: Nullable.t<bool>,
}

@send external parse: (t, string) => result = "parse"
@send external parseWithOptions: (t, string, options) => result = "parse"
