/* Posts whose edit the PDS saved but the AppView never showed. The PDS now
 * holds a CID the AppView doesn't, so another edit would always fail the swap
 * check, and the AppView only takes one edit anyway. */
let uris = Set.make()
let listeners = Set.make()

let markEditUnconfirmed = uri => {
  uris->Set.add(uri)
  for listener of listeners->Set.asIterable {
    listener()
  }
}

let subscribe = listener => {
  listeners->Set.add(listener)
  () => listeners->Set.delete(listener)->ignore
}

let useIsEditUnconfirmed = uri =>
  React.useSyncExternalStore(~subscribe, ~getSnapshot=() => uris->Set.has(uri))
