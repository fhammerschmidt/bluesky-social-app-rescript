module Types = GifPickerTypes
module V = Bindings.JsValue
let maxRecentGifs = 20
type storage
@module("#/storage") external account: storage = "account"
@send external read: (storage, (string, string)) => Nullable.t<array<Types.gif>> = "get"
@send external remove: (storage, (string, string)) => unit = "remove"
@send external write: (storage, (string, string), array<Types.gif>) => unit = "set"

let readValid = did => {
  let stored = account->read((did, "recentGifs"))->Nullable.toOption->Option.getOr([])

  // Storage is typed Gif[] but older persisted values can be strings/null.
  if (
    stored->Array.some(item =>
      typeof(item) != #object || V.toUnknown(item) === V.toUnknown(Nullable.null)
    )
  ) {
    account->remove((did, "recentGifs"))
    []
  } else {
    stored
  }
}

type result = {getRecents: unit => array<Types.gif>, addRecent: Types.gif => unit, hasRecents: bool}

let useRecentGifs = () => {
  let {currentAccount} = DmInfoPanelUi.useSession()
  let did = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let getRecents = () =>
    switch did {
    | Some(did) if V.isTruthy(did) => readValid(did)
    | _ => []
    }
  let addRecent = (gif: Types.gif) =>
    switch did {
    | Some(did) if V.isTruthy(did) =>
      let existing = readValid(did)
      let deduped = existing->Array.filter(g => g.id !== gif.id)
      let updated = Array.concat([gif], deduped)->Array.slice(~start=0, ~end=maxRecentGifs)
      account->write((did, "recentGifs"), updated)
    | _ => ()
    }
  {
    getRecents,
    addRecent,
    hasRecents: switch did {
    | Some(did) if V.isTruthy(did) => readValid(did)->Array.length > 0
    | _ => false
    },
  }
}
