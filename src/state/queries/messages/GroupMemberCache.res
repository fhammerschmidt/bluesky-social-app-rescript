module Types = GroupChatQueryTypes

type members = array<ProfileModeration.view>
type memberGroup = {memberCount: float}
type groupCount = {@as("memberCount") updatedMemberCount: float}
type groupUnread = {@as("unreadJoinRequestCount") updatedUnreadCount: int}
type countKind = {@as("kind") updatedKind: memberGroup}
type membersOnly = {@as("members") updatedMembers: members}
type memberKind = {@as("members") changedMembers: members, @as("kind") changedKind: memberGroup}

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external groupSchema: LexiconBindings.schema<memberGroup> = "groupConvo"

type snapshot = {
  prevConvo: Nullable.t<Types.convo>,
  prevListEntries: array<(ReactQuery.queryKey, Nullable.t<Types.listData>)>,
  prevMemberList: Nullable.t<members>,
}

let capture = (queryClient, convoId) => {
  let prevConvo = ReactQuery.getQueryData(queryClient, ConvoCache.convoKey(convoId))
  let prevListEntries = ReactQuery.getQueriesData(
    queryClient,
    {queryKey: [ConvoCache.convoListKey]},
  )
  let prevMemberList = ReactQuery.getQueryData(
    queryClient,
    ListConvoMembers.listConvoMembersQueryKey(convoId),
  )
  {prevConvo, prevListEntries, prevMemberList}
}

let updateSingle = (queryClient, convoId, updater) =>
  ReactQuery.updateQueryData(queryClient, ConvoCache.convoKey(convoId), (
    prev: Nullable.t<Types.convo>,
  ) =>
    switch prev {
    | Nullable.Value(convo) => updater(convo)->Nullable.make
    | _ => Nullable.undefined
    }
  )->ignore

let updateList = (queryClient, convoId, updater) =>
  ReactQuery.setQueriesData(queryClient, {queryKey: [ConvoCache.convoListKey]}, (
    prev: Nullable.t<Types.listData>,
  ) =>
    switch prev {
    | Nullable.Value(data) if JsValue.isTruthy(data.pages) =>
      Types.copyUpdate(data, () => {
        Types.updatedListPages: data.pages->JsArray.map(
          page =>
            Types.copyUpdate(
              page,
              () => {
                Types.updatedPageConvos: page.convos->JsArray.map(
                  convo => convo.id == convoId ? updater(convo) : convo,
                ),
              },
            ),
        ),
      })->Nullable.make
    | _ => Nullable.undefined
    }
  )->ignore

let updateMembers = (queryClient, convoId, updater) =>
  ReactQuery.updateQueryData(queryClient, ListConvoMembers.listConvoMembersQueryKey(convoId), (
    prev: Nullable.t<members>,
  ) =>
    switch prev {
    | Nullable.Value(members) => updater(members)->Nullable.make
    | _ => Nullable.undefined
    }
  )->ignore

let rollback = (queryClient, convoId, snapshot) => {
  if JsValue.isTruthy(snapshot.prevConvo) {
    ReactQuery.setQueryData(queryClient, ConvoCache.convoKey(convoId), snapshot.prevConvo)->ignore
  }
  for entry of Array.asIterable(snapshot.prevListEntries) {
    let (key, data) = entry
    ReactQuery.setQueryData(queryClient, key, data)->ignore
  }
  if JsValue.isTruthy(snapshot.prevMemberList) {
    ReactQuery.setQueryData(
      queryClient,
      ListConvoMembers.listConvoMembersQueryKey(convoId),
      snapshot.prevMemberList,
    )->ignore
  }
}

let concatenateMembers = (before, additions) => {
  let members = []
  JsArray.pushSpread(members, before)->ignore
  JsArray.pushSpread(members, additions)->ignore
  members
}

let append = (additions, convo: Types.convo) =>
  switch LexiconBindings.asType(groupSchema, convo.kind) {
  | Nullable.Value(group) =>
    Types.copyUpdate(convo, () => {
      changedMembers: concatenateMembers(convo.members, additions),
      changedKind: Types.copyUpdate(group, () => {
        updatedMemberCount: group.memberCount + Int.toFloat(Array.length(additions)),
      }),
    })
  | _ => convo
  }

let remove = (members, convo: Types.convo) => {
  let nextMembers =
    convo.members->Array.filter(m => !Array.includes(members, ProfileModeration.did(m)))
  let removed = JsArray.rawLength(convo.members) - JsArray.rawLength(nextMembers)
  switch LexiconBindings.asType(groupSchema, convo.kind) {
  | Nullable.Value(group) =>
    Types.copyUpdate(convo, () => {
      changedMembers: nextMembers,
      changedKind: Types.copyUpdate(group, () => {
        updatedMemberCount: Math.max(0.0, group.memberCount - removed),
      }),
    })
  | _ => Types.copyUpdate(convo, () => {updatedMembers: nextMembers})
  }
}

let markRead = (convo: Types.convo) =>
  switch LexiconBindings.asType(groupSchema, convo.kind) {
  | Nullable.Value(group) =>
    Types.copyUpdate(convo, () => {
      updatedKind: Types.copyUpdate(group, () => {updatedUnreadCount: 0}),
    })
  | _ => convo
  }
