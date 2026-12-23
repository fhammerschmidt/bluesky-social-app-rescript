module Lingui = Bindings.Lingui
type method

type errorCode = [
  | #AccountSuspended
  | #BlockedActor
  | #BlockedSubject
  | #ConvoLocked
  | #InsufficientRole
  | #InvalidConvo
  | #MemberLimitReached
  | #NotFollowedBySender
  | #RecipientNotFound
  | #UserForbidsGroups
]

@module("#/lexicons") @scope(("chat", "bsky", "group")) external addMembers: method = "addMembers"

@module("#/lib/xrpc-error")
external matchError: (unknown, method) => option<errorCode> = "matchXrpcError"

let getAddGroupMembersErrorMessage = error =>
  switch matchError(error, addMembers) {
  | Some(#BlockedSubject) =>
    Lingui.msg({
      message: "Members could not be added because you have blocked one of the selected accounts.",
    })
  | Some(#BlockedActor) =>
    Lingui.msg({
      message: "Members could not be added because one of the selected accounts has blocked you.",
    })
  | _ => Lingui.msg({message: "Failed to add members"})
  }
