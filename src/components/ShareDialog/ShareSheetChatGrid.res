@get external account: BadgeUi.session => Nullable.t<BadgeUi.account> = "currentAccount"

type accountStorage
@module("#/storage") external accountStorage: accountStorage = "account"

@send
external getHadChats: (accountStorage, (string, [#shareSheetHasChats])) => Nullable.t<bool> = "get"

@send
external setHadChats: (accountStorage, (string, [#shareSheetHasChats]), bool) => unknown = "set"

let rememberHasChats = (did, hasChats) =>
  setHadChats(accountStorage, (did, #shareSheetHasChats), hasChats)->ignore

let useShowChatGrid = enabled => {
  let currentAccount = account(BadgeUi.useSession())
  let did = switch currentAccount {
  | Nullable.Value(account) => Nullable.make(account.did)
  | _ => Nullable.undefined
  }
  // Read one time on sheet open, not on account/query rerenders.
  let initial = JsArray.BabelHead.fromPair(
    ReactState.useLazyNullableBoolState(() =>
      JsValue.isTruthy(did)
        ? getHadChats(accountStorage, (Nullable.getUnsafe(did), #shareSheetHasChats))
        : Nullable.undefined
    ),
  )
  let hadChats = JsArray.BabelHead.read(initial)
  let chats = RecentChatsQuery.useRecentChats(
    Nullable.make({RecentChatsQuery.layout: #grid, enabled}),
  )
  let hasChats = switch chats {
  | Nullable.Value(chats) => Nullable.make(JsArray.rawLength(chats) > 0.0)
  | _ => Nullable.undefined
  }
  React.useEffect2(() => {
    if JsValue.isTruthy(did) && hasChats !== Nullable.undefined {
      rememberHasChats(Nullable.getUnsafe(did), Nullable.getUnsafe(hasChats))
    }
    None
  }, (did, hasChats))
  enabled &&
  switch hasChats {
  | Nullable.Value(hasChats) => hasChats
  | _ => hadChats !== Nullable.make(false)
  }
}
