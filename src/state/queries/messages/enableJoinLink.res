module Types = GroupChatQueryTypes

let run = (client, id, ()) =>
  RescriptAtproto.Client.call(client, Types.enableJoinLink, {convoId: id})

let optimisticLink = ((), group: Types.group) =>
  group.joinLink->Option.map(link =>
    () => Types.copyUpdate(link, () => {Types.updatedStatus: "enabled"})
  )

let useEnableJoinLink = (convoId, options) =>
  JoinLinkMutation.useMutation(convoId, options, run, optimisticLink, true)
