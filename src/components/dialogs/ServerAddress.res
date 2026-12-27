// The two provider dialogs share normalization and the local recent-address
// history. This does not resolve an identity or make network requests.
type formHandle = {getFormState: unit => Null.t<string>}

@module("#/state/persisted")
external readHistory: [#pdsAddressHistory] => option<array<string>> = "get"

@module("#/state/persisted")
external writeHistory: ([#pdsAddressHistory], array<string>) => promise<unit> = "write"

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
  ReactState.useStringArrayState(readHistory(#pdsAddressHistory)->Option.getOr([]))

let remember = (address, history, setHistory) => {
  if !(history->Array.includes(address)) {
    let newHistory = [address]->Array.concat(history->Array.slice(~start=0, ~end=4))
    setHistory(newHistory)
    writeHistory(#pdsAddressHistory, newHistory)->ignore
  }
}
