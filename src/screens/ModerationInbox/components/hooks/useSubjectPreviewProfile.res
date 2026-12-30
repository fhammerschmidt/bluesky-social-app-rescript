module Profile = ProfileModeration
module Lingui = Bindings.Lingui

type result = {
  query: ReactQuery.fullQueryResult<Profile.view>,
  profile: Nullable.t<Profile.view>,
  opts: Nullable.t<Profile.options>,
  moderation: Nullable.t<Profile.decision>,
  name: string,
  handle: option<string>,
}

let useSubjectPreviewProfile = did => {
  let {translate: l} = Lingui.useLingui()
  let opts = PostUi.useModerationOpts()
  let query = ProfileQueries.useProfileQuery({did: did})
  let profile = query->ReactQuery.fullDataObserved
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
    JsValue.isTruthy(name) ? name : l(Lingui.msgTag`Account`)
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
