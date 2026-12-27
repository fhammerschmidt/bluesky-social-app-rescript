module Types = GroupChatQueryTypes

let run = (client, id, {joinRule, requireApproval}: Types.updateRule) =>
  RescriptAtproto.Client.call(client, Types.editJoinLink, {convoId: id, joinRule, requireApproval})

let optimisticLink = ({joinRule, requireApproval}: Types.updateRule, group: Types.group) =>
  group.joinLink->Option.map(link =>
    () =>
      Types.copyUpdate(link, () => {
        Types.updatedRule: joinRule,
        updatedApproval: requireApproval,
      })
  )

let useEditJoinLink = (convoId, options) =>
  JoinLinkMutation.useMutation(convoId, options, run, optimisticLink, false)
