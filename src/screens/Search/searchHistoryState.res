module Profile = Bindings.ProfileModeration
module V = Bindings.JsValue

type storage
type key = [#searchTermHistory | #searchAccountHistory]
@module("#/storage") external account: storage = "account"

@module("#/storage")
external useStorage: (storage, (string, key)) => (option<array<string>>, array<string> => unit) =
  "useStorage"

type profileQuery = {handles: array<string>, maintainData: bool}
type profiles = {profiles: array<Profile.view>}
type result = {data: option<profiles>}

@module("#/state/queries/profile")
external useProfilesQuery: profileQuery => result = "useProfilesQuery"

type historyState = {
  termHistory: array<string>,
  accountHistory: array<string>,
  accountHistoryProfiles: option<profiles>,
  updateSearchHistory: (string, option<SearchParams.filters>) => unit,
  updateProfileHistory: Profile.view => unit,
  deleteSearchHistoryItem: string => unit,
  deleteProfileHistoryItem: Profile.view => unit,
  clearAllHistory: unit => unit,
}

let useHistory = (ax, did): historyState => {
  let scope = did->Nullable.toOption->Option.getOr("pwi")
  let (history, setTermHistory) = useStorage(account, (scope, #searchTermHistory))
  let termHistory = history->Option.getOr([])
  let (history, setAccountHistory) = useStorage(account, (scope, #searchAccountHistory))
  let accountHistory = history->Option.getOr([])
  let {data: accountHistoryProfiles} = useProfilesQuery({
    handles: accountHistory,
    maintainData: true,
  })

  let updateSearchHistory = React.useCallback2((q, searchFilters) =>
    if q !== "" {
      // Retain the old plain-string format for term-only history.
      let item = SearchParams.serializeHistoryEntry(q, searchFilters->Option.getOr(dict{}))
      let newHistory =
        [item]
        ->Array.concat(termHistory->Array.filter(search => search !== item))
        ->Array.slice(~start=0, ~end=6)
      setTermHistory(newHistory)
    }
  , (termHistory, setTermHistory))

  let updateProfileHistory = React.useCallback2(item => {
    let did = Profile.did(item)
    let newHistory =
      [did]
      ->Array.concat(accountHistory->Array.filter(p => p !== Profile.did(item)))
      ->Array.slice(~start=0, ~end=10)
    setAccountHistory(newHistory)
  }, (accountHistory, setAccountHistory))

  let deleteSearchHistoryItem = React.useCallback2(
    item => setTermHistory(termHistory->Array.filter(search => search !== item)),
    (termHistory, setTermHistory),
  )

  let deleteProfileHistoryItem = React.useCallback2(
    item => setAccountHistory(accountHistory->Array.filter(p => p !== Profile.did(item))),
    (accountHistory, setAccountHistory),
  )

  let clearAllHistory = React.useCallback5(() => {
    ax->PostUi.metric(
      "search:recent:clearAll",
      dict{
        "termCount": V.toUnknown(termHistory->Array.length),
        "profileCount": V.toUnknown(accountHistory->Array.length),
      },
    )
    setTermHistory([])
    setAccountHistory([])
  }, (ax, termHistory, accountHistory, setTermHistory, setAccountHistory))

  {
    termHistory,
    accountHistory,
    accountHistoryProfiles,
    updateSearchHistory,
    updateProfileHistory,
    deleteSearchHistoryItem,
    deleteProfileHistoryItem,
    clearAllHistory,
  }
}
