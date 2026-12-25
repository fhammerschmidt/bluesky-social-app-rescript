type props = {
  post: RescriptAtproto.PostView.t,
  modui: Bindings.ProfileModeration.ui,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

let \"POST_META_NO_CONTENT_OFFSET": Bindings.NativeStyle.t
let \"POST_EMBED_NO_CONTENT_OFFSET": Bindings.NativeStyle.t
let maybeApplyGalleryOffsetStyles: ([#meta | #embed], props) => Bindings.NativeStyle.t
