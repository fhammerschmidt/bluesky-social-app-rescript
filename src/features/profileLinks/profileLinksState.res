module Client = RescriptAtproto.Client
module Types = ProfileLinkTypes

@module("#/state/preferences/ModerationOptions")
external useModerationOpts: unit => Nullable.t<ProfileLinkModeration.options> = "useModerationOpts"

@get
external profileLinks: ProfileModeration.view => Nullable.t<array<ProfileLinkModeration.view>> =
  "links"

// Empty until moderation settings load, so a hidden link never flashes in.
let useProfileViewLinks = profile =>
  switch useModerationOpts() {
  | Nullable.Value(opts) if JsValue.isTruthy(opts) =>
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

let ownProfileLinksQueryKey = did =>
  StructuredQueryKey.createQueryKey(
    "ownProfileLinks",
    ({did: did}: keyArgs),
    None,
  )->StructuredQueryKey.asQueryKey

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

type writeResult = {refs: array<Record.recordRef>, deleteRemoved: unit => promise<unit>}

@module("#/lib/strings/errors") external isNetworkError: JsPromise.reason => bool = "isNetworkError"

@module("#/lib/xrpc-error")
external isRecordNotFoundError: JsPromise.reason => bool = "isRecordNotFoundError"

type safeLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"

let deleteRemovedFor = (pdsClient, did, removed: array<Types.profileLink>) =>
  NativeControl.createAwaitGuard(
    _ =>
      Promise.all(
        removed->Array.map(link =>
          pdsClient->Client.delete(
            profileLinkSchema,
            {
              repo: did,
              rkey: RescriptAtproto.AtUri.make(
                Option.getUnsafe(link.uri),
              )->RescriptAtproto.AtUri.rkey,
            },
          )
        ),
      ),
    () => (),
    reason =>
      if !isNetworkError(reason) {
        logError("Failed to delete profile link records", {safeMessage: reason})
      },
  )

let useWriteProfileLinks = () => {
  let pdsClient = usePdsClient()
  async (did, links: array<Types.profileLink>, existing: array<Types.profileLink>) => {
    let existingByUri =
      existing
      ->Array.filterMap(link =>
        link.uri->Option.filter(JsValue.isTruthy)->Option.map(uri => (uri, link))
      )
      ->Map.fromArray
    let refs = await Promise.all(
      links->Array.map(async link => {
        let before =
          link.uri
          ->Option.filter(JsValue.isTruthy)
          ->Option.flatMap(uri => existingByUri->Map.get(uri))
        switch before {
        | Some(before)
          if JsValue.isTruthy(before.uri) &&
          JsValue.isTruthy(before.cid) &&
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
          | Some(uri) if JsValue.isTruthy(uri) =>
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
        link.uri->Option.mapOr(false, uri => JsValue.isTruthy(uri) && !(kept->Set.has(uri)))
      )
    {refs, deleteRemoved: deleteRemovedFor(pdsClient, did, removed)}
  }
}

// Keep the cached links in editor order and attach the saved refs.
let useSetOwnProfileLinksCache = () => {
  let queryClient = ReactQuery.useQueryClient()
  (did, links: array<Types.profileLink>, refs: array<Record.recordRef>) => {
    queryClient
    ->ReactQuery.setStructuredQueryData(
      ownProfileLinksQueryKey(did),
      links->Array.mapWithIndex((link, i) => {
        let r = refs->Array.getUnsafe(i)
        {...link, uri: r.uri, cid: r.cid}
      }),
    )
    ->ignore
  }
}

// The owner's repository keeps the original icon blob, unlike the public view.
type profileRecord = {links?: array<Record.recordRef>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external profileSchema: Client.recordSchema<profileRecord> = "profile"

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external readLinkSchema: Client.recordSchema<Record.linkValue> = "link"

type ownerRefs = Missing | Refs(option<array<Record.recordRef>>)

let readOwnerRefs = NativeControl.createPreparedAwaitRecovery(
  input => input,
  _ => None,
  (_, _) => (),
  ((client, did)) => client->Client.getByRepo(profileSchema, {repo: did}),
  (_, result) => Refs(result.Client.value.links),
  (_, reason) =>
    if isRecordNotFoundError(reason) {
      Missing
    } else {
      JsExn.throw(reason)
    },
)

let readLink = NativeControl.createPreparedAwaitRecovery(
  input => input,
  _ => None,
  (_, _) => (),
  ((client, did, ref_: Record.recordRef)) =>
    client->Client.getRecord(
      readLinkSchema,
      {repo: did, rkey: RescriptAtproto.AtUri.make(ref_.uri)->RescriptAtproto.AtUri.rkey},
    ),
  (_, result) => Some({
    Record.uri: RescriptAtproto.AtUri.uriStringToString(result.Client.uri),
    cid: RescriptAtproto.Identifiers.cidToString(result.cid),
    value: result.value,
  }),
  (_, reason) =>
    if isRecordNotFoundError(reason) {
      None
    } else {
      JsExn.throw(reason)
    },
)

type queryOptions = {enabled?: bool}

let useOwnProfileLinksQuery = (did, options: option<queryOptions>) => {
  let pdsClient = usePdsClient()
  let enabled = options->Option.flatMap(({?enabled}) => enabled)->Option.getOr(true)
  ReactQuery.useEnabledStaleQuery({
    queryKey: ownProfileLinksQueryKey(did),
    enabled,
    staleTime: ListQueryContext.oneMinute,
    queryFn: async () =>
      switch await readOwnerRefs((pdsClient, did)) {
      | Missing => []
      | Refs(refs) =>
        let records = await Promise.all(
          refs->Option.getOr([])->Array.map(ref_ => readLink((pdsClient, did, ref_))),
        )
        Record.linksFromRecords(Nullable.fromOption(refs), records->Array.filterMap(value => value))
      },
  })
}

@module("#/lib/constants") external linkFaviconProxy: unit => string = "LINK_FAVICON_PROXY"
type uploadResult = {blob: RescriptAtproto.BlobRef.t}

@module("#/lib/api")
external uploadBlob: (Client.t, BrowserMedia.blob, string) => promise<uploadResult> = "uploadBlob"

type uploadedIcon = {icon: RescriptAtproto.BlobRef.t, previewUrl: string}

let uploadIcon = NativeControl.createPreparedAwaitRecovery(
  input => input,
  _ => None,
  (_, _) => (),
  ((pdsClient, blob)) =>
    Promise.all2((uploadBlob(pdsClient, blob, "image/png"), MediaUtil.blobToDataUri(blob))),
  (_, ({blob}, previewUrl)) => Some({icon: blob, previewUrl}),
  (_, reason) => {
    if !isNetworkError(reason) {
      logError("Failed to upload profile link icon", {safeMessage: reason})
    }
    None
  },
)

let useUploadLinkIcon = () => {
  let pdsClient = usePdsClient()
  async url => {
    let controller = Abort.make()
    let timeout = Timer.setTimeout(() => Abort.abort(controller), 8000.)
    let blob = try {
      let response = await Fetch.fetchNoStore(
        linkFaviconProxy() ++ Url.encodeURIComponent(url) ++ "&fresh=true",
        {signal: Abort.signal(controller), cache: #"no-store"},
      )
      if (
        Fetch.ok(response) &&
        Fetch.getHeader(Fetch.responseHeaders(response), "content-type") === Null.make("image/png")
      ) {
        Some(await Fetch.blob(response))
      } else {
        None
      }
    } catch {
    | _ => None
    }
    Timer.clearTimeout(timeout)
    switch blob {
    | Some(blob) => await uploadIcon((pdsClient, blob))
    | None => None
    }
  }
}
