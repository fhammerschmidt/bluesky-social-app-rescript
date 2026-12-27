module Types = GroupChatQueryTypes
module Cache = GroupMemberCache
module Client = RescriptAtproto.Client

type variables = {members: array<string>, profiles: Cache.members}
type params = {convoId: string, members: array<string>}
type response = {convo: Types.convo, addedMembers: Nullable.t<Cache.members>}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external addMembers: Client.method<params, response> = "addMembers"

type memberTag = {@as("$type") kindTag: string}
type kind = {@as("$type") kind: string, role: string, addedBy: option<ProfileModeration.view>}
type profileOverride = {@as("$type") profileTag: string, kind: kind}

let optimisticProfiles = (profiles, myProfile) => {
  let addedBy =
    myProfile
    ->Nullable.toOption
    ->Option.map(profile =>
      Types.copyUpdate(profile, () => {kindTag: "chat.bsky.actor.defs#profileViewBasic"})
    )
  profiles->JsArray.map(profile =>
    Types.copyUpdate(profile, () => {
      profileTag: "chat.bsky.actor.defs#profileViewBasic",
      kind: {kind: "chat.bsky.actor.defs#groupConvoMember", role: "standard", addedBy},
    })
  )
}

let useAddGroupMembers = (convoId: option<string>, options: Types.mutationCallbacks<response>) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let currentAccount = ListQueryContext.useSession().currentAccount
  let {data: myProfile} = ListQueryContext.useOptionalProfileQuery({
    did: currentAccount->Nullable.toOption->Option.map(account => account.did),
  })
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async ({members}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, addMembers, {convoId: id, members})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimistic: ({profiles}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        let snapshot = Cache.capture(queryClient, id)
        let optimisticMembers = optimisticProfiles(profiles, myProfile)
        Cache.updateSingle(queryClient, id, Cache.append(optimisticMembers, _))
        Cache.updateList(queryClient, id, Cache.append(optimisticMembers, _))
        Cache.updateMembers(queryClient, id, prev =>
          Cache.concatenateMembers(prev, optimisticMembers)
        )
        Some(snapshot)
      | _ => None
      },
    commitOptimistic: (data: response) => {
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        ReactQuery.setQueryData(queryClient, ConvoCache.convoKey(id), data.convo)->ignore
        Cache.updateList(queryClient, id, _ => data.convo)
      | _ => ()
      }
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    failOptimistic: (reason, _, context) => {
      Types.logRawError(reason)
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        Cache.rollback(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
