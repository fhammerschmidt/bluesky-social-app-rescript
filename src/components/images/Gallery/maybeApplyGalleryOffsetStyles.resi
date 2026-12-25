type props = {
  post: RescriptAtproto.PostView.t,
  modui: ProfileModeration.ui,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

let \"POST_META_NO_CONTENT_OFFSET": NativeStyle.t
let \"POST_EMBED_NO_CONTENT_OFFSET": NativeStyle.t
let maybeApplyGalleryOffsetStyles: ([#meta | #embed], props) => NativeStyle.t
