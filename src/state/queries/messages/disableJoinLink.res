module Types = GroupChatQueryTypes

let run = (client, id, ()) =>
  RescriptAtproto.Client.call(client, Types.disableJoinLink, {convoId: id})

let optimisticLink = ((), group: Types.group) =>
  group.joinLink->Option.map(link =>
    () => Types.copyUpdate(link, () => {Types.updatedStatus: "disabled"})
  )

let useDisableJoinLink = (convoId, options) =>
  JoinLinkMutation.useMutation(convoId, options, run, optimisticLink, true)
