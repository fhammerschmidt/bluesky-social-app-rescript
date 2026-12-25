module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
type query = {data: Nullable.t<Profile.view>, isPending: bool}
type queryInput = {did: option<string>}
@module("#/state/queries/profile") external useProfileQuery: queryInput => query = "useProfileQuery"

type result = {
  query: query,
  profile: Nullable.t<Profile.view>,
  opts: Nullable.t<Profile.options>,
  moderation: Nullable.t<Profile.decision>,
  name: string,
  handle: option<string>,
}

let useSubjectPreviewProfile = did => {
  let {translate: l} = Lingui.useLingui()
  let opts = PostUi.useModerationOpts()
  let query = useProfileQuery({did: did})
  let profile = query.data
  let moderation = switch (profile, opts) {
  | (Nullable.Value(profile), Nullable.Value(opts)) =>
    Nullable.make(Profile.moderate(profile, opts))
  | _ => Nullable.undefined
  }
  let name = switch (profile, moderation) {
  | (Nullable.Value(profile), Nullable.Value(moderation)) =>
    let name = CreateSanitizedDisplayName.createSanitizedDisplayName(
      profile,
      Some(false),
      Nullable.make(PostUi.displayNameUi(moderation, #displayName)),
    )
    Bindings.JsValue.isTruthy(name) ? name : l(Lingui.msgTag`Account`)
  | _ => l(Lingui.msgTag`Account`)
  }
  let handle = switch (profile, moderation) {
  | (Nullable.Value(profile), Nullable.Value(moderation))
    if !Profile.blur(PostUi.displayNameUi(moderation, #displayName)) =>
    Some(Handles.sanitizeHandle(Profile.handle(profile), Some("@"), None))
  | _ => None
  }
  {query, profile, opts, moderation, name, handle}
}
