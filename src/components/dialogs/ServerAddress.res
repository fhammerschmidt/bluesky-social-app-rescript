// The two provider dialogs share normalization and the local recent-address
// history. This does not resolve an identity or make network requests.
type formHandle = {getFormState: unit => Null.t<string>}

let ensureScheme = address =>
  if String.startsWith(address, "http://") || String.startsWith(address, "https://") {
    address
  } else if address === "localhost" || String.startsWith(address, "localhost:") {
    `http://${address}`
  } else {
    `https://${address}`
  }

let normalize = address => {
  let address = address->String.trim->String.toLowerCase
  address === "" ? Null.null : Null.make(ensureScheme(address))
}

let useHistory = () =>
  ReactState.useStringArrayState(
    PersistedStore.get(PersistedSchema.Key.pdsAddressHistory)->Option.getOr([]),
  )

let remember = (address, history, setHistory) => {
  if !(history->Array.includes(address)) {
    let newHistory = [address]->Array.concat(history->Array.slice(~start=0, ~end=4))
    setHistory(newHistory)
    PersistedStore.write(PersistedSchema.Key.pdsAddressHistory, Some(newHistory))->ignore
  }
}
