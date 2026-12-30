module Client = RescriptAtproto.Client
module Record = BskyProfile

@unboxed
type updates = Update(Record.record => Record.record) | Values(Record.record)

type checkCommitted = (Nullable.t<ProfileModeration.view>, JsPromise.reason) => bool

type params = {
  profile: ProfileModeration.view,
  updates: updates,
  newUserAvatar?: Null.t<MediaImageTypes.imageMeta>,
  newUserBanner?: Null.t<MediaImageTypes.imageMeta>,
  checkCommitted?: checkCommitted,
}

type uploadResult = Client.uploadBody

@module("#/lib/async/until")
external until: (
  int,
  float,
  checkCommitted,
  unit => promise<ProfileModeration.view>,
) => promise<bool> = "until"

@get external rawDisplayName: ProfileModeration.view => option<string> = "displayName"
@get external rawDescription: ProfileModeration.view => option<string> = "description"
@get external rawPronouns: ProfileModeration.view => option<string> = "pronouns"
@get external links: ProfileModeration.view => Nullable.t<array<Record.strongRef>> = "links"

let textOrAbsent = text =>
  switch text {
  | Some(text) if text !== "" => Some(text)
  | _ => None
  }

let uploadMedia = (client, media: Nullable.t<MediaImageTypes.imageMeta>) =>
  switch media {
  | Nullable.Value(media) => Some(UploadBlob.uploadBlob(client, Uri(media.path), Some(media.mime)))
  | _ => None
  }

let updateRecord = async (
  existing: Nullable.t<Record.record>,
  updates,
  avatar,
  banner,
  avatarUpload: option<promise<uploadResult>>,
  bannerUpload: option<promise<uploadResult>>,
) => {
  let next: Record.record = existing->Nullable.toOption->Option.getOr(({}: Record.record))
  let next = switch updates {
  | Update(update) => update(next)
  | Values(fields) =>
    next.displayName = textOrAbsent(fields.displayName)
    next.description = textOrAbsent(fields.description)
    if JsObject.hasProperty(fields, "pinnedPost") {
      next.pinnedPost = fields.pinnedPost
    }
    if JsObject.hasProperty(fields, "links") {
      next.links = fields.links
    }
    if JsObject.hasProperty(fields, "pronouns") {
      next.pronouns = textOrAbsent(fields.pronouns)
    }
    next
  }
  switch avatarUpload {
  | Some(upload) =>
    let {blob} = await upload
    next.avatar = Some(blob)
  | None if avatar === Nullable.Null => next.avatar = None
  | None => ()
  }
  switch bannerUpload {
  | Some(upload) =>
    let {blob} = await upload
    next.banner = Some(blob)
  | None if banner === Nullable.Null => next.banner = None
  | None => ()
  }
  next
}

let mediaCommitted = (requested, fresh, previous) =>
  switch requested {
  | Nullable.Undefined => true
  | Null => !JsValue.isTruthy(fresh) && fresh !== previous
  | Value(_) => fresh !== previous
  }

let defaultCommitted = (profile, updates, avatar, banner, fresh) =>
  switch fresh {
  | Nullable.Value(fresh) =>
    mediaCommitted(avatar, ProfileModeration.avatar(fresh), ProfileModeration.avatar(profile)) &&
    mediaCommitted(banner, ProfileModeration.banner(fresh), ProfileModeration.banner(profile)) &&
    switch updates {
    | Update(_) => true
    | Values(fields) =>
      (!JsObject.hasProperty(fields, "links") ||
      links(fresh)
      ->Nullable.toOption
      ->Option.getOr([])
      ->Array.map(ref => ref.cid)
      ->Array.join(",") ===
        fields.links->Option.getOr([])->Array.map(ref => ref.cid)->Array.join(",")) &&
      (!JsObject.hasProperty(fields, "pronouns") ||
      textOrAbsent(rawPronouns(fresh)) === textOrAbsent(fields.pronouns)) &&
      rawDisplayName(fresh) === fields.displayName &&
      rawDescription(fresh) === fields.description
    }
  | _ => false
  }

let whenAppViewReady = async (client, actor, committed) => {
  let _ = await until(5, 1000.0, committed, async () =>
    await client->Client.call(ProfileQueries.getProfile, {actor: actor})
  )
}

// Undefined means no media change; explicit null removes the existing image.
let nullableMedia = media =>
  switch media {
  | None => Nullable.undefined
  | Some(Null.Null) => Nullable.null
  | Some(Value(media)) => Nullable.make(media)
  }

let useProfileUpdateMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let updateProfileVerificationCache = UseUpdateProfileVerificationCache.useUpdateProfileVerificationCache()
  ReactQuery.useAsyncSuccessMutation({
    ReactQuery.mutationFn: async (
      {profile, updates, ?newUserAvatar, ?newUserBanner, ?checkCommitted}: params,
    ) => {
      let newUserAvatar = nullableMedia(newUserAvatar)
      let newUserBanner = nullableMedia(newUserBanner)
      let avatarUpload = uploadMedia(pdsClient, newUserAvatar)
      let bannerUpload = uploadMedia(pdsClient, newUserBanner)

      (
        await pdsClient->Client.call(Record.upsertProfile, existing =>
          updateRecord(existing, updates, newUserAvatar, newUserBanner, avatarUpload, bannerUpload)
        )
      )->ignore
      let committed =
        checkCommitted->Option.getOr((fresh, _) =>
          defaultCommitted(profile, updates, newUserAvatar, newUserBanner, fresh)
        )
      await whenAppViewReady(appviewClient, ProfileModeration.did(profile), committed)
    },
    onSuccess: async (_, {profile}) => {
      queryClient
      ->ReactQuery.invalidateQueries({
        queryKey: ProfileQueries.\"RQKEY"(ProfileModeration.did(profile)),
      })
      ->ignore
      queryClient
      ->ReactQuery.invalidateQueries({
        queryKey: ProfileQueries.profilesQueryKey([ProfileModeration.did(profile)]),
      })
      ->ignore
      await updateProfileVerificationCache({profile: profile})
    },
  })
}
