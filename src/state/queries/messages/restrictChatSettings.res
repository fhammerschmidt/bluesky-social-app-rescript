module Client = RescriptAtproto.Client

type props = {
  client: Client.t,
  restrictIncoming?: bool,
  restrictGroupInvites?: bool,
}

@module("#/logger") @scope("logger") external warn: string => unit = "warn"
@module("#/logger") @scope("logger") external error: string => unit = "error"

// Both restrictions modify the same account-PDS record. Preserve the cached
// values for dimensions that aren't being restricted and write them together.
let restrictChatSettings = async ({client, ?restrictIncoming, ?restrictGroupInvites}: props) =>
  switch Client.did(client)->Nullable.toOption {
  | Some(did) if did !== "" =>
    let restrictIncoming = restrictIncoming->Option.getOr(false)
    let restrictGroupInvites = restrictGroupInvites->Option.getOr(false)
    let cached =
      Data.getOtherRequiredDataFromCache({did: did})->Option.flatMap(data => data.actorDeclaration)
    if cached->Option.isNone && (!restrictIncoming || !restrictGroupInvites) {
      warn("restrictChatSettings: cache miss, falling back to defaults for unrestricted dimensions")
    }
    let incoming = cached->Option.map(record => record.allowIncoming)
    let invites = cached->Option.flatMap(record => record.allowGroupInvites)
    let record: ActorDeclaration.declaration = {
      kind: #"chat.bsky.actor.declaration",
      allowIncoming: restrictIncoming ? "none" : incoming->Option.getOr("following"),
      allowGroupInvites: ?(restrictGroupInvites ? Some("none") : invites),
    }
    if incoming !== Some(record.allowIncoming) || invites !== record.allowGroupInvites {
      try {
        let _ = await RetryInterop.networkRetry(3.0, () =>
          Client.put(client, ActorDeclaration.declarationSchema, record, {repo: did, rkey: "self"})
        )
        Data.setOtherRequiredDataActorDeclarationCache({did, actorDeclaration: record})
      } catch {
      | _ => error("restrictChatSettings: failed to set chat declaration")
      }
    }
  | _ => ()
  }
