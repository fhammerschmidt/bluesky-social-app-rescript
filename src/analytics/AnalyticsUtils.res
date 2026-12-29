// Keep memoized metadata identity, including the marker consumed by the provider.
@set external setMetaMarker: (Metadata.mergeableMetadata, bool) => unit = "__meta"
@module("#/lib/constants") external service: string = "BSKY_SERVICE"

let useMeta = (metadata: option<Metadata.mergeableMetadata>) =>
  switch React.useMemo1(() => metadata, [metadata]) {
  | Some(value) =>
    setMetaMarker(value, true)
    Some(value)
  | None => None
  }

let accountToSessionMetadata = (account: option<SessionAccount.t>): option<
  Metadata.sessionMetadata,
> =>
  account->Option.map(account => {
    Metadata.did: account.did,
    isBskyPds: account.service->String.startsWith(service),
  })
