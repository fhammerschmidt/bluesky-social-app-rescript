let groupChatSearchLimit = 100

type input = {searchText: string, enabled: bool, isPeopleLoading: bool}
type result = {groups: array<Util.convoWithDetails>, isLoading: bool}

@module("react") external useStringState: string => (string, string => unit) = "useState"
@send external at: (array<DmListQueries.page>, int) => Nullable.t<DmListQueries.page> = "at"
@get_index external first: (array<DmListQueries.page>, int) => DmListQueries.page = ""

/** Search recent complete chat data, otherwise fetch the first 100 group chats. */
let useGroupChatSearch = (props: input) => {
  let {?currentAccount} = BadgeUi.useSession()
  let (matchedText, setMatchedText) = useStringState(props.searchText)
  if !props.isPeopleLoading && matchedText != props.searchText {
    setMatchedText(props.searchText)
  }
  let query = matchedText->String.trim->String.toLocaleLowerCase
  let recent = DmListQueries.useListConvosQuery({
    enabled: props.enabled,
    status: #accepted,
    lockStatus: #unlocked,
  }).data
  let recentIsComplete = switch recent {
  | Nullable.Value(recent) =>
    switch recent.pages->at(-1) {
    | Nullable.Value(page) => !JsValue.isTruthy(page.cursor)
    | _ => true
    }
  | _ => false
  }
  let {data: allGroups, isLoading} = DmListQueries.useListConvosQuery({
    enabled: props.enabled && props.searchText->String.trim->String.length > 0 && !recentIsComplete,
    status: #accepted,
    lockStatus: #unlocked,
    kind: #group,
    limit: groupChatSearchLimit,
  })
  let convoViews = switch recent {
  | Nullable.Value(recent) if recentIsComplete =>
    Some(recent.pages->Array.flatMap(page => page.convos))
  | _ =>
    switch allGroups {
    | Nullable.Value(allGroups) => Some((allGroups.pages->first(0)).convos)
    | _ => None
    }
  }
  switch convoViews {
  | Some(convoViews) if props.enabled && JsValue.isTruthy(query) =>
    let groups = []
    let iterator = convoViews->Array.values
    let rec visit = () =>
      switch iterator->IteratorObject.next {
      | Iterator.Return(_) => ()
      | Iterator.Yield({value: convoView}) =>
        switch Util.parseConvoView(convoView, currentAccount->Option.map(account => account.did)) {
        | Null.Value(convo)
          if convo.kind == #group &&
            (convo->Util.groupDetails).name->String.toLocaleLowerCase->String.includes(query) =>
          groups->Array.push(convo)->ignore
        | _ => ()
        }
        visit()
      }
    visit()
    {groups, isLoading: false}
  | _ => {groups: [], isLoading: !recentIsComplete && isLoading}
  }
}
