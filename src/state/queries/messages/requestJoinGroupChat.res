module Types = GroupChatQueryTypes
@module("./list-conversation-requests") external requestsKeyRoot: string = "RQKEY_ROOT"

let useRequestJoinGroupChat = (options: option<Types.mutationCallbacks<Types.joinResponse>>) => {
  let client = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  let options = options->Option.getOr({})
  let onSuccess = options.onSuccess
  let onError = options.onError
  ReactQuery.useMutationWithVariableCallbacks({
    mutationFn: async (params: Types.codeParams) => {
      if !hasSession {
        JsError.throwWithMessage("Must be logged in to join")
      }
      if !JsValue.isTruthy(params.code) {
        JsError.throwWithMessage("No invite code")
      }
      await RescriptAtproto.Client.call(client, Types.requestJoin, {code: params.code})
    },
    onSuccess: (data, _) => {
      ReactQuery.invalidateQueries(queryClient, {queryKey: [requestsKeyRoot]})->ignore
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    onError: (reason, _) => {
      Types.logError("Failed to join group chat", {safeMessage: reason})
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
