module Client = RescriptAtproto.Client

type params = {name: string, members: array<string>}
type response = {convo: DmLexicon.convo}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external createGroup: Client.method<params, response> = "createGroup"

let useCreateGroupChat = (options: GroupChatQueryTypes.mutationCallbacks<response>) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.useChatClient()
  let {?onSuccess, ?onError} = options
  ReactQuery.useResultCallbackMutation({
    runResult: async ({name, members}: params) =>
      await Client.call(client, createGroup, {name, members}),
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
