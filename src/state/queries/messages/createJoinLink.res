module Types = GroupChatQueryTypes

let run = (client, id, {joinRule, requireApproval}: Types.updateRule) =>
  RescriptAtproto.Client.call(
    client,
    Types.createJoinLink,
    {convoId: id, joinRule, requireApproval},
  )

let optimisticLink = ({joinRule, requireApproval}: Types.updateRule, _) => Some(
  () => {
    Types.tag: "chat.bsky.group.defs#joinLinkView",
    code: "",
    enabledStatus: "enabled",
    joinRule,
    requireApproval,
    createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
  },
)

let useCreateJoinLink = (convoId, options) =>
  JoinLinkMutation.useMutation(convoId, options, run, optimisticLink, false)
