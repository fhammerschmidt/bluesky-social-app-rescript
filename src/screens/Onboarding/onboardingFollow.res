module Client = RescriptAtproto.Client

type packReference = {uri: string, cid: string}

type followRecord = {
  @as("$type") tag: [#"app.bsky.graph.follow"],
  subject: string,
  createdAt: string,
  via: option<packReference>,
}

type followWrite = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
  collection: [#"app.bsky.graph.follow"],
  rkey: string,
  value: followRecord,
}

type applyWritesParams = {repo: string, writes: array<followWrite>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: Client.method<applyWritesParams, unknown> = "applyWrites"

type getFollowsParams = {actor: string, limit: int}
type followsResult = {follows: array<Bindings.ProfileModeration.view>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getFollows: Client.method<getFollowsParams, followsResult> = "getFollows"

let whenFollowsIndexed = async (appviewClient, actor, fn) => {
  let _ = await StarterPackQueryContext.until(5, 1000., fn, () =>
    Client.call(appviewClient, getFollows, {actor, limit: 1})
  )
}

let bulkWriteFollows = async (pdsClient, appviewClient, dids, via) => {
  let did = Client.assertDid(pdsClient)
  let followRecords = dids->Array.map(subject => {
    tag: #"app.bsky.graph.follow",
    subject,
    createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
    via,
  })
  let followWrites = followRecords->Array.map(value => {
    tag: #"com.atproto.repo.applyWrites#create",
    collection: #"app.bsky.graph.follow",
    rkey: RescriptAtproto.Tid.nextString(),
    value,
  })
  let chunks = RescriptAtproto.CommonWeb.chunkArray(followWrites, 50)
  for writes of chunks {
    let _ = await Client.call(pdsClient, applyWrites, {repo: did, writes})
  }
  await whenFollowsIndexed(appviewClient, did, (res, _) =>
    switch res {
    | Nullable.Value(res) => Array.length(res.follows) != 0
    | _ => false
    }
  )
  let followUris = Map.make()
  for write of followWrites {
    followUris->Map.set(
      write.value.subject,
      "at://" ++ did ++ "/app.bsky.graph.follow/" ++ write.rkey,
    )
  }
  followUris
}
