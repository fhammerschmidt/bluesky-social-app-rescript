module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
type labelerParams = {did: option<string>, enabled: bool}
type labelerQuery = {data: Nullable.t<Profile.labeler>}

@module("#/state/queries/labeler")
external useLabelerInfoQuery: labelerParams => labelerQuery = "useLabelerInfoQuery"

let serviceName = (moderationService, labeler, moderationOpts, l) => {
  switch (labeler, moderationOpts) {
  | (Nullable.Value(labeler), Nullable.Value(opts)) =>
    let creator = Profile.labelerCreator(labeler)
    Some(
      CreateSanitizedDisplayName.createSanitizedDisplayName(
        creator,
        Some(false),
        Nullable.make(PostUi.displayNameUi(Profile.moderate(creator, opts), #displayName)),
      ),
    )
  | _ =>
    switch moderationService {
    | Some(did) if Bindings.JsValue.isTruthy(did) && Moderation.isAppLabeler(Moderation.Did(did)) =>
      Some(l(Lingui.msgTag`Bluesky Moderation Service`))
    | _ => moderationService
    }
  }
}

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"

module NotFound = {
  type props = {}
  @module("#/view/screens/NotFound") external make: React.component<props> = "NotFoundScreen"
}

module Content = {
  type props = {contentContainerStyle: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}
