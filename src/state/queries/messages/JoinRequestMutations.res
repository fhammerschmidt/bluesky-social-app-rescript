module Client = RescriptAtproto.Client
module Types = GroupChatQueryTypes
module Requests = ListJoinRequests
module Members = ListConvoMembers

type action = [#approve | #reject]
type params = {convoId: string, member: string}
type variables = {member: string}
// Approve returns the joined conversation; reject has an empty response object.
// This common raw output view preserves either original SDK object unchanged.
type response = {convo?: Types.convo}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external approve: Client.method<params, response> = "approveJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external reject: Client.method<params, response> = "rejectJoinRequest"

type snapshot = {
  prevRequests: Nullable.t<Requests.data>,
  prevMembers: Nullable.t<array<ProfileModeration.view>>,
}

type requestOverride = {@as("requests") updatedRequests: array<Requests.request>}
type pageOverride = {@as("pages") updatedPages: array<Requests.page>}

let useJoinRequestMutation = (
  action: action,
  convoId: option<string>,
  options: Types.mutationCallbacks<response>,
) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async ({member}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        await Client.call(client, action == #approve ? approve : reject, {convoId: id, member})
      | _ => JsError.throwWithMessage("No convoId provided")
      },
    prepareOptimistic: ({member}: variables) =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        let requestsKey = Requests.createListJoinRequestsQueryKey({convoId: id})
        let prevRequests: Nullable.t<Requests.data> = ReactQuery.getQueryData(
          queryClient,
          requestsKey,
        )
        let requestedByProfile = switch prevRequests {
        | Nullable.Value(data) =>
          data.pages
          ->JsArray.flatMap(page => page.requests)
          ->JsArray.findRaw(request => ProfileModeration.did(request.requestedBy) == member)
          ->Nullable.toOption
          ->Option.map(request => request.requestedBy)
        | _ => None
        }
        ReactQuery.updateQueryData(queryClient, requestsKey, (prev: Nullable.t<Requests.data>) =>
          switch prev {
          | Nullable.Value(data) if JsValue.isTruthy(data.pages) =>
            Types.copyUpdate(data, () => {
              updatedPages: data.pages->JsArray.map(
                page =>
                  Types.copyUpdate(
                    page,
                    () => {
                      updatedRequests: page.requests->Array.filter(
                        request => ProfileModeration.did(request.requestedBy) != member,
                      ),
                    },
                  ),
              ),
            })->Nullable.make
          | _ => prev
          }
        )->ignore
        let prevMembers = switch (action, requestedByProfile) {
        | (#approve, Some(profile)) =>
          let membersKey = Members.listConvoMembersQueryKey(id)
          let previous = ReactQuery.getQueryData(queryClient, membersKey)
          ReactQuery.updateQueryData(queryClient, membersKey, prev =>
            switch prev {
            | Nullable.Value(members)
              if !(members->Array.some(m => ProfileModeration.did(m) == member)) =>
              GroupMemberCache.concatenateMembers(members, [profile])->Nullable.make
            | _ => prev
            }
          )->ignore
          previous
        | _ => Nullable.undefined
        }
        Some({prevRequests, prevMembers})
      | _ => None
      },
    commitOptimistic: data => {
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: Requests.createListJoinRequestsQueryKey({convoId: id})},
        )->ignore
        if action == #approve {
          ReactQuery.invalidateQueries(
            queryClient,
            {queryKey: Members.listConvoMembersQueryKey(id)},
          )->ignore
        }
      | _ => ()
      }
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    failOptimistic: (reason, _, context) => {
      Types.logRawError(reason)
      switch (convoId, context) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        if JsValue.isTruthy(snapshot.prevRequests) {
          ReactQuery.setQueryData(
            queryClient,
            Requests.createListJoinRequestsQueryKey({convoId: id}),
            snapshot.prevRequests,
          )->ignore
        }
        if action == #approve && JsValue.isTruthy(snapshot.prevMembers) {
          ReactQuery.setQueryData(
            queryClient,
            Members.listConvoMembersQueryKey(id),
            snapshot.prevMembers,
          )->ignore
        }
      | _ => ()
      }
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
