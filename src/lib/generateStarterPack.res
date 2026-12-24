type profile = Bindings.ProfileModeration.view

type referenceListRecord = {
  name: string,
  description: option<string>,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  avatar: unit,
  createdAt: string,
  purpose: [#"app.bsky.graph.defs#referencelist"],
}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listSchema: RescriptAtproto.Client.recordSchema<referenceListRecord> = "list"

type listItemRecord = {
  @as("$type") tag: [#"app.bsky.graph.listitem"],
  subject: string,
  list: string,
  createdAt: string,
}

type createWrite = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
  collection: [#"app.bsky.graph.listitem"],
  value: listItemRecord,
}

type applyWritesParams = {repo: string, writes: array<createWrite>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: RescriptAtproto.Client.method<applyWritesParams, unknown> = "applyWrites"

type listProps = {
  name: string,
  description?: string,
  descriptionFacets?: array<Bindings.RichText.facet>,
  profiles: array<profile>,
  client: RescriptAtproto.Client.t,
}

let createListItem = (did, listUri): createWrite => {
  tag: #"com.atproto.repo.applyWrites#create",
  collection: #"app.bsky.graph.listitem",
  value: {
    tag: #"app.bsky.graph.listitem",
    subject: did,
    list: listUri,
    createdAt: Date.make()->Date.toISOString,
  },
}

let createStarterPackList = async (props: listProps) => {
  let {name, profiles, client} = props
  if profiles->Array.length == 0 {
    JsError.throwWithMessage("No profiles given")
  }
  let list = await client->RescriptAtproto.Client.createDefault(
    listSchema,
    {
      name,
      description: props.description,
      descriptionFacets: props.descriptionFacets,
      avatar: (),
      createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
      purpose: #"app.bsky.graph.defs#referencelist",
    },
  )
  if !Bindings.JsValue.isTruthy(list) {
    JsError.throwWithMessage("List creation failed")
  }
  let chunks = RescriptAtproto.CommonWeb.chunkArray(profiles, 200)
  for profilesChunk of chunks {
    let _ = await client->RescriptAtproto.Client.call(
      applyWrites,
      {
        repo: RescriptAtproto.Client.assertDid(client),
        writes: profilesChunk->Array.map(profile =>
          createListItem(
            Bindings.ProfileModeration.did(profile),
            RescriptAtproto.AtUri.uriStringToString(list.uri),
          )
        ),
      },
    )
  }
  list
}

type profileParams = {actor: string}
type searchParams = {q: string, limit: int}
type searchResult = {actors: array<profile>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfile: RescriptAtproto.Client.method<profileParams, profile> = "getProfile"

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external searchActors: RescriptAtproto.Client.method<searchParams, searchResult> = "searchActors"

type starterRecord = {name: string, list: string, createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external starterPackSchema: RescriptAtproto.Client.recordSchema<starterRecord> = "starterpack"

type generateOptions = {
  onSuccess: RescriptAtproto.Client.writeRef => unit,
  onError: JsError.t => unit,
}

let useGenerateStarterPackMutation = ({onSuccess, onError}: generateOptions) => {
  let l = Bindings.Lingui.useLingui().translate
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async () => {
      let profile = ref(Nullable.undefined)
      let profiles = ref(Nullable.undefined)
      let _ = await Promise.all([
        (
          async () => {
            profile := Nullable.make(
              await appviewClient->RescriptAtproto.Client.call(
                getProfile,
                {actor: RescriptAtproto.Client.assertDid(pdsClient)},
              ),
            )
          }
        )(),
        (
          async () => {
            let {actors} = await appviewClient->RescriptAtproto.Client.call(
              searchActors,
              {q: encodeURIComponent("*"), limit: 49},
            )
            profiles := Nullable.make(
              actors->Array.filter(actor =>
                switch Bindings.ProfileModeration.viewer(actor) {
                | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.following)
                | _ => false
                }
              ),
            )
          }
        )(),
      ])
      let (profile, profiles) = switch (profile.contents, profiles.contents) {
      | (Nullable.Value(profile), Value(profiles))
        if Bindings.JsValue.isTruthy(profile) && Bindings.JsValue.isTruthy(profiles) => (
          profile,
          profiles,
        )
      | _ => JsError.throwWithMessage("ERROR_DATA")
      }
      if profiles->Array.length < 7 {
        JsError.throwWithMessage("NOT_ENOUGH_FOLLOWERS")
      }
      let displayName = Helpers.enforceLen(
        Nullable.make(
          switch Bindings.ProfileModeration.displayName(profile) {
          | Some(name) if Bindings.JsValue.isTruthy(name) =>
            DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
          | _ =>
            `@${Handles.sanitizeHandle(Bindings.ProfileModeration.handle(profile), None, None)}`
          },
        ),
        25.0,
        Some(true),
        None,
      )
      let starterPackName = l(
        Bindings.Lingui.msgTag`${Bindings.Lingui.Text(displayName)}'s Starter Pack`,
      )
      let list = await createStarterPackList({name: starterPackName, profiles, client: pdsClient})
      await pdsClient->RescriptAtproto.Client.createDefault(
        starterPackSchema,
        {
          name: starterPackName,
          list: RescriptAtproto.AtUri.uriStringToString(list.uri),
          createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
        },
      )
    },
    onSuccess: async (data, _) => {
      await StarterPackQueryContext.whenAppViewReady(
        appviewClient,
        RescriptAtproto.AtUri.uriStringToString(data.uri),
        StarterPackQueryContext.hasPackUri,
      )
      onSuccess(data)->ignore
    },
    onError: error => onError(error)->ignore,
  })
}
