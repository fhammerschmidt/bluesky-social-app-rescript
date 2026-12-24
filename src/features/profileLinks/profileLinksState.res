module Client = RescriptAtproto.Client
module Types = ProfileLinkTypes

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<Bindings.ProfileLinkModeration.options> =
  "useModerationOpts"

@get
external profileLinks: Bindings.ProfileModeration.view => Nullable.t<
  array<Bindings.ProfileLinkModeration.view>,
> = "links"

// Empty until moderation settings load, so a hidden link never flashes in.
let useProfileViewLinks = profile =>
  switch useModerationOpts() {
  | Nullable.Value(opts) if Bindings.JsValue.isTruthy(opts) =>
    Record.linksFromProfileView(
      Record.filterModeratedLinkViews(profile->profileLinks, opts)->Nullable.fromOption,
    )
  | _ => []
  }

type flags = {isAgeRestricted: bool}
type ageAssurance = {flags: flags}
@module("#/ageAssurance") external useAgeAssurance: unit => ageAssurance = "useAgeAssurance"
let useCanEditProfileLinks = () => !useAgeAssurance().flags.isAgeRestricted

type keyArgs = {did: string}

@module("#/state/queries/util")
external createQueryKey: (string, keyArgs) => Bindings.ReactQuery.queryKey = "createQueryKey"

let ownProfileLinksQueryKey = did => createQueryKey("ownProfileLinks", {did: did})

let iconCid = (icon: option<RescriptAtproto.BlobRef.t>) =>
  switch icon->Nullable.fromOption {
  | Nullable.Value(icon) => Nullable.make(RescriptAtproto.BlobRef.cidString(icon))
  | Null => Nullable.null
  | Undefined => Nullable.undefined
  }

let sameIcon = (a, b) => iconCid(a) === iconCid(b)

@module("#/state/session") external usePdsClient: unit => Client.t = "usePdsClient"

type writeRecord = {
  url: string,
  title: option<string>,
  icon: option<RescriptAtproto.BlobRef.t>,
  createdAt: string,
}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external profileLinkSchema: Client.recordSchema<writeRecord> = "link"

type deleteRemovedFor = (Client.t, string, array<Types.profileLink>) => unit => promise<unit>
type writeResult = {refs: array<Record.recordRef>, deleteRemoved: unit => promise<unit>}

// The original TS shell supplies the cleanup's native catch, which must
// retain arbitrary JavaScript rejection values. No additional async hop.
let useWriteProfileLinksCore = (deleteRemovedFor: deleteRemovedFor) => {
  let pdsClient = usePdsClient()
  async (did, links: array<Types.profileLink>, existing: array<Types.profileLink>) => {
    let existingByUri =
      existing
      ->Array.filterMap(link =>
        link.uri->Option.filter(Bindings.JsValue.isTruthy)->Option.map(uri => (uri, link))
      )
      ->Map.fromArray
    let refs = await Promise.all(
      links->Array.map(async link => {
        let before =
          link.uri
          ->Option.filter(Bindings.JsValue.isTruthy)
          ->Option.flatMap(uri => existingByUri->Map.get(uri))
        switch before {
        | Some(before)
          if Bindings.JsValue.isTruthy(before.uri) &&
          Bindings.JsValue.isTruthy(before.cid) &&
          before.url === link.url &&
          before.title === link.title &&
          sameIcon(before.icon, link.icon) => {
            Record.uri: before.uri->Option.getUnsafe,
            cid: before.cid->Option.getUnsafe,
          }
        | _ =>
          let record = {
            url: link.url,
            title: link.title,
            icon: link.icon,
            createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
          }
          let res = switch before->Option.flatMap(before => before.uri) {
          | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
            await pdsClient->Client.put(
              profileLinkSchema,
              record,
              {repo: did, rkey: RescriptAtproto.AtUri.make(uri)->RescriptAtproto.AtUri.rkey},
            )
          | _ => await pdsClient->Client.create(profileLinkSchema, record, {repo: did})
          }
          {
            Record.uri: res.uri->RescriptAtproto.AtUri.uriStringToString,
            cid: res.cid->RescriptAtproto.Identifiers.cidToString,
          }
        }
      }),
    )
    let kept = refs->Array.map(ref => ref.uri)->Set.fromArray
    let removed =
      existing->Array.filter(link =>
        link.uri->Option.mapOr(false, uri =>
          Bindings.JsValue.isTruthy(uri) && !(kept->Set.has(uri))
        )
      )
    {refs, deleteRemoved: deleteRemovedFor(pdsClient, did, removed)}
  }
}

// Keep the cached links in editor order and attach the saved refs.
let useSetOwnProfileLinksCache = () => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  (did, links: array<Types.profileLink>, refs: array<Record.recordRef>) => {
    queryClient
    ->Bindings.ReactQuery.setStructuredQueryData(
      ownProfileLinksQueryKey(did),
      links->Array.mapWithIndex((link, i) => {
        let r = refs->Array.getUnsafe(i)
        {...link, uri: r.uri, cid: r.cid}
      }),
    )
    ->ignore
  }
}
