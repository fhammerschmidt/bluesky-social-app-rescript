module Client = RescriptAtproto.Client
module Types = GroupChatQueryTypes

type keyArgs = {convoId: string}
type keyOptions = {}
let \"RQKEY_ROOT" = "listConvoMembers"

@module("#/state/queries/util")
external createKey: (string, keyArgs) => (string, keyArgs, keyOptions) = "createQueryKey"

let listConvoMembersQueryKey = convoId => createKey(\"RQKEY_ROOT", {convoId: convoId})

type params = {convoId: string, cursor: option<string>, limit: int}
type page = {members: array<ProfileModeration.view>, cursor: option<string>}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getMembers: Client.method<params, page> = "getConvoMembers"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external thirtyMinutes: float = "THIRTY"

type props = {convoId: string, placeholderData?: array<ProfileModeration.view>}

let useListConvoMembersQuery = (props: props) => {
  let client = ListQueryContext.useChatClient()
  let convoId = props.convoId
  ReactQuery.usePlaceholderValueQuery({
    valuePlaceholderKey: listConvoMembersQueryKey(convoId),
    valuePlaceholderRun: async () => {
      let members = []
      let cursor = ref(None)
      while true {
        let data = await Client.call(
          client,
          getMembers,
          {convoId, cursor: cursor.contents, limit: 50},
        )
        JsArray.pushSpread(members, data.members)->ignore
        cursor := data.cursor
        if !JsValue.isTruthy(cursor.contents) {
          break
        }
      }
      members
    },
    valuePlaceholderStaleTime: thirtyMinutes,
    valuePlaceholder: props.placeholderData,
  })
}

let matchingMembers = (members, did) =>
  NativeControl.flatMapGenerator(
    () => Array.asIterable(members),
    member => Array.asIterable(ProfileModeration.did(member) == did ? [member] : []),
  )

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: array<(
        ReactQuery.queryKey,
        Nullable.t<array<ProfileModeration.view>>,
      )> = ReactQuery.getQueriesData(queryClient, {queryKey: [\"RQKEY_ROOT"]})
      entries->Array.asIterable
    },
    ((_, data)) =>
      switch data {
      | Nullable.Value(members) => matchingMembers(members, did)
      | _ => Array.asIterable([])
      },
  )
