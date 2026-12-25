type accountStorage
@module("#/storage") external accountStorage: accountStorage = "account"

@send
external getSavedFeed: (accountStorage, (string, [#lastSelectedHomeFeed])) => option<string> = "get"

@send
external saveFeed: (
  accountStorage,
  (Nullable.t<string>, [#lastSelectedHomeFeed]),
  Nullable.t<string>,
) => unit = "set"

@module("#/env") external isWeb: bool = "IS_WEB"

let stateContext = React.createContext((Nullable.null: Nullable.t<string>))
Bindings.ReactState.setContextDisplayName(stateContext, "SelectedFeedStateContext")
let setContext = React.createContext((_: Nullable.t<string>) => ())
Bindings.ReactState.setContextDisplayName(setContext, "SelectedFeedSetContext")

let storageKey = "lastSelectedHomeFeed"

let nonempty = value => value->Option.filter(Bindings.JsValue.isTruthy)

let explicitFeed = () =>
  if Bindings.BrowserLocation.pathname == "/" {
    Bindings.Url.params(Bindings.BrowserLocation.search)
    ->Bindings.Url.get("feed")
    ->Null.toOption
    ->nonempty
  } else {
    None
  }

let browserFeed = () =>
  switch explicitFeed() {
  | Some(_) as feed => feed
  | None =>
    Bindings.BrowserStorage.sessionStorage
    ->Bindings.BrowserStorage.getItem(storageKey)
    ->Null.toOption
    ->nonempty
  }

let getInitialFeed = did => {
  let feed = switch isWeb ? browserFeed() : None {
  | Some(_) as feed => feed
  | None =>
    did
    ->nonempty
    ->Option.flatMap(did => getSavedFeed(accountStorage, (did, #lastSelectedHomeFeed))->nonempty)
  }
  switch feed {
  | Some(feed) => Nullable.make(feed)
  | None => Nullable.null
  }
}

@get external accountDid: BadgeUi.account => Nullable.t<string> = "did"
type props = {children?: React.element}

@get external rawChildren: props => React.element = "children"

let \"Provider" = React.component((props: props) => {
  let children = rawChildren(props)
  let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
  let did = () =>
    switch currentAccount {
    | Some(account) => accountDid(account)
    | None => Nullable.undefined
    }
  let (state, setState) = Bindings.ReactState.useLazyNullableStringState(() =>
    getInitialFeed(did()->Nullable.toOption)
  )
  let save = React.useCallback1(feed => {
    setState(feed)
    if isWeb {
      Bindings.NativeControl.tryCatchSync(
        () =>
          Bindings.BrowserStorage.sessionStorage->Bindings.BrowserStorage.setItem(storageKey, feed),
        _ => (),
      )
    }
    if Bindings.JsValue.isTruthy(did()) {
      accountStorage->saveFeed((did(), #lastSelectedHomeFeed), feed)
    }
  }, [did()])
  React.jsx(
    stateContext->React.Context.provider,
    {
      value: state,
      children: React.jsx(
        setContext->React.Context.provider,
        {
          value: save,
          children,
        },
      ),
    },
  )
})

let make = \"Provider"
let useSelectedFeed = () => React.useContext(stateContext)
let useSetSelectedFeed = () => React.useContext(setContext)
