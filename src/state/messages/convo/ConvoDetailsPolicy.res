module Store = ConvoMessageStore
module State = ConvoStateTypes

// Conversation details themselves belong to the app. Use a typed record
// update for them, but preserve all open fields in SDK views and shadow patches.
let applyShadowToConvo = (convo: Util.convoWithDetails, did, shadow) => {
  let index = convo.members->Array.findIndex(member => ProfileModeration.did(member) === did)
  if index === -1 {
    None
  } else {
    let member = convo.members->Array.getUnsafe(index)
    if ProfileShadow.isProfileShadowApplied(member, shadow) {
      None
    } else {
      let members = convo.members->Array.copy
      let next = ProfileShadow.mergeShadow(member, shadow)
      members->Array.setUnsafe(index, next)
      let primaryMember = switch convo.primaryMember {
      | Some(primary) if ProfileModeration.did(primary) === did => Some(next)
      | primary => primary
      }
      Some({...convo, members, primaryMember})
    }
  }
}

let applyProfileShadow = (service: Store.service, did, shadow) => {
  let changedRelated = switch service.relatedProfiles->Map.get(did) {
  | Some(profile) if !ProfileShadow.isProfileShadowApplied(profile, shadow) =>
    service.relatedProfiles->Map.set(did, ProfileShadow.mergeShadow(profile, shadow))
    true
  | _ => false
  }
  let changedConvo = switch service.convo {
  | Some(convo) =>
    switch applyShadowToConvo(convo, did, shadow) {
    | Some(next) =>
      service.convo = Some(next)
      true
    | None => false
    }
  | None => false
  }
  changedRelated || changedConvo
}

let applyProfileShadows = (service: Store.service) => {
  // Reapply accumulated state after server data overwrites cached profiles.
  for entry of service.profileShadows->Map.entries->IteratorObject.asIterable {
    let (did, shadow) = entry
    applyProfileShadow(service, did, shadow)->ignore
  }
}

let mergeProfileShadow = (service: Store.service, did, shadow: ProfileShadow.patch) => {
  // Accumulate even while the member is absent; history may load it later.
  let previous = service.profileShadows->Map.get(did)->Option.getOr({})
  service.profileShadows->Map.set(did, GroupChatQueryTypes.copyUpdate(previous, () => shadow))
  if applyProfileShadow(service, did, shadow) {
    Store.commit(service)
  }
}

let cacheMembers = (service: Store.service, convo: Util.convoWithDetails) => {
  for member of Array.asIterable(convo.members) {
    service.relatedProfiles->Map.set(ProfileModeration.did(member), member)
  }
}

let parse = (service: Store.service, view) => Util.parseConvoView(view, Some(service.senderUserDid))

let setConvo = (service: Store.service, view) => {
  switch parse(service, view) {
  | Null.Value(convo) => service.convo = Some(convo)
  | Null.Null => ()
  }
  service.convo->Option.forEach(convo => cacheMembers(service, convo))
  applyProfileShadows(service)
}

type updates = {
  status?: [#accepted],
  muted?: bool,
  kind?: State.groupDetails,
  members?: array<ProfileModeration.view>,
}

let updateConvo = (service: Store.service, updates: updates) =>
  switch service.convo {
  | Some(previous) =>
    let view = GroupChatQueryTypes.copyUpdate(previous.view, () => updates)
    let convo = switch parse(service, view) {
    | Null.Value(convo) => convo
    | Null.Null => previous
    }
    service.convo = Some(convo)
    cacheMembers(service, convo)
    applyProfileShadows(service)
  | None => ()
  }

let markConvoAccepted = service => {
  updateConvo(service, {status: #accepted})
  Store.commit(service)
}

let updateMuted = (service, muted) => {
  updateConvo(service, {muted: muted})
  Store.commit(service)
}

@get external groupDetails: Util.convoWithDetails => State.groupDetails = "details"

let requireGroup = (service: Store.service, operation) =>
  switch service.convo {
  | Some(convo) if convo.kind === #group => groupDetails(convo)
  | _ => JsError.throwWithMessage(`${operation} can only be called on group convo`)
  }

let updateGroupName = (service, name) => {
  let details = requireGroup(service, "updateGroupName")
  updateConvo(service, {kind: GroupChatQueryTypes.copyUpdate(details, () => {"name": name})})
  Store.commit(service)
}

let updateGroupMembers = (service, members, memberCount) => {
  let details = requireGroup(service, "updateGroupMembers")
  updateConvo(
    service,
    {members, kind: GroupChatQueryTypes.copyUpdate(details, () => {"memberCount": memberCount})},
  )
  Store.commit(service)
}

let updateJoinLink = (service, joinLink) => {
  let details = requireGroup(service, "updateJoinLink")
  updateConvo(
    service,
    {kind: GroupChatQueryTypes.copyUpdate(details, () => {"joinLink": joinLink})},
  )
  Store.commit(service)
}

let updateLockStatus = (service, lockStatus, lockStatusModerationOverride) => {
  let details = requireGroup(service, "updateLockStatus")
  updateConvo(
    service,
    {
      kind: GroupChatQueryTypes.copyUpdate(details, () =>
        {"lockStatus": lockStatus, "lockStatusModerationOverride": lockStatusModerationOverride}
      ),
    },
  )
  Store.commit(service)
}
