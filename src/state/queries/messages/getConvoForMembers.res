module Client = RescriptAtproto.Client

type params = {members: array<string>}
type response = {convo: DmLexicon.convo}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvoForMembers: Client.method<params, response> = "getConvoForMembers"

let useGetConvoForMembers = (options: GroupChatQueryTypes.mutationCallbacks<response>) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let {?onSuccess, ?onError} = options
  ReactQuery.useResultCallbackMutation({
    runResult: async members => await Client.call(client, getConvoForMembers, {members: members}),
    resultSuccess: data => {
      ConversationQueries.precacheConvoQuery(queryClient, data.convo)
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    resultError: error => {
      GroupChatQueryTypes.logRawError(error)
      onError->Option.forEach(callback => callback(error)->ignore)
    },
  })
}
