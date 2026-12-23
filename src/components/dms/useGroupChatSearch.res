module JsValue = Bindings.JsValue
module Dm = DmLexicon

let groupChatSearchLimit = 100

type input = {searchText: string, enabled: bool, isPeopleLoading: bool}
type result = {groups: array<Util.convoWithDetails>, isLoading: bool}

type queryOptions = {
  enabled: bool,
  status: [#accepted],
  lockStatus: [#unlocked],
  kind?: [#group],
  limit?: int,
}

type page = {convos: array<Dm.convo>, cursor: Nullable.t<string>}
type queryData = {pages: array<page>}
type queryResult = {data: Nullable.t<queryData>, isLoading: bool}

@module("#/state/queries/messages/list-conversations")
external useListConvosQuery: queryOptions => queryResult = "useListConvosQuery"

@module("react") external useStringState: string => (string, string => unit) = "useState"
@send external at: (array<page>, int) => Nullable.t<page> = "at"
@get_index external first: (array<page>, int) => page = ""

/** Search recent complete chat data, otherwise fetch the first 100 group chats. */
let useGroupChatSearch = (props: input) => {
  let {?currentAccount} = BadgeUi.useSession()
  let (matchedText, setMatchedText) = useStringState(props.searchText)
  if !props.isPeopleLoading && matchedText != props.searchText {
    setMatchedText(props.searchText)
  }
  let query = matchedText->String.trim->String.toLocaleLowerCase
  let recent = useListConvosQuery({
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
  let {data: allGroups, isLoading} = useListConvosQuery({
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
