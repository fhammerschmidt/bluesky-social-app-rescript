module Types = GroupChatQueryTypes
@module("./list-conversation-requests") external requestsKeyRoot: string = "RQKEY_ROOT"
type requestList

@module("./list-conversation-requests")
external optimisticDeleteJoinRequest: (string, Nullable.t<requestList>) => Nullable.t<requestList> =
  "optimisticDeleteJoinRequest"

let useWithdrawJoinGroupChatRequest = (
  options: option<Types.mutationCallbacks<Types.withdrawalResponse>>,
) => {
  let client = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  let options = options->Option.getOr({})
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useMutationWithVariableCallbacks({
    mutationFn: async (params: Types.convoParams) => {
      if !hasSession {
        JsError.throwWithMessage("Must be logged in to withdraw a join request")
      }
      if !JsValue.isTruthy(params.convoId) {
        JsError.throwWithMessage("No convoId provided")
      }
      await RescriptAtproto.Client.call(
        client,
        Types.withdrawJoinRequest,
        {convoId: params.convoId},
      )
    },
    onSuccess: (data, params) => {
      ReactQuery.setQueriesData(queryClient, {queryKey: [requestsKeyRoot]}, old =>
        optimisticDeleteJoinRequest(params.convoId, old)
      )->ignore
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    onError: (reason, _) => {
      Types.logError("Failed to withdraw join request", {safeMessage: reason})
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
