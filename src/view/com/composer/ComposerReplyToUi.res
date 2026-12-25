module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings
module Ui = RescriptUi

type atoms = {
  flex_row: Style.t,
  align_start: Style.t,
  pt_xs: Style.t,
  pb_lg: Style.t,
  mb_md: Style.t,
  mx_lg: Style.t,
  border_b: Style.t,
  user_select_text: Style.t,
  flex_1: Style.t,
  pl_md: Style.t,
  pr_sm: Style.t,
  gap_2xs: Style.t,
  align_center: Style.t,
  pr_xs: Style.t,
  font_semi_bold: Style.t,
  text_md: Style.t,
  leading_snug: Style.t,
  flex_shrink: Style.t,
  pl_xs: Style.t,
  flex_shrink_0: Style.t,
  gap_md: Style.t,
  flex_grow: Style.t,
  rounded_xs: Style.t,
  overflow_hidden: Style.t,
  mt_2xs: Style.t,
  mx_xs: Style.t,
  relative: Style.t,
  absolute: Style.t,
  inset_0: Style.t,
  justify_center: Style.t,
  text_xs: Style.t,
  text_center: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@get external borderContrastMedium: Ui.themeAtoms => Style.t = "border_contrast_medium"
@get external shadowSm: Ui.themeAtoms => Style.t = "shadow_sm"
@get external contrast600: Ui.palette => string = "contrast_600"
@get external black: Ui.palette => string = "black"
@get external white: Ui.palette => string = "white"
@module("#/alf") @scope("utils") external alpha: (string, float) => string = "alpha"

type replyTo = {
  author: Profile.view,
  embed: Nullable.t<Lex.viewEmbed>,
  moderation: Nullable.t<Profile.decision>,
  text: string,
}

@get external pronouns: Profile.view => Nullable.t<string> = "pronouns"
@get external displayName: Profile.view => Nullable.t<string> = "displayName"
@get external handle: Profile.view => string = "handle"
type associated = {labeler: Nullable.t<bool>}
@get external associated: Profile.view => Nullable.t<associated> = "associated"
@get external blur: Profile.ui => bool = "blur"

let moderationUi = (decision, kind) =>
  switch decision {
  | Nullable.Value(decision) => Nullable.make(decision->Profile.ui(kind))
  | _ => Nullable.undefined
  }

let isBlurred = (decision, kind) =>
  switch moderationUi(decision, kind) {
  | Nullable.Value(ui) => ui->blur
  | _ => false
  }

module Avatar = {
  type props = {
    size: float,
    profile: Profile.view,
    moderation: Nullable.t<Profile.ui>,
    @as("type") kind: [#labeler | #user],
    disableNavigation: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module BodyText = {
  type props = {style: Style.t, numberOfLines: option<float>, emoji: bool, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

type quote = dict<unknown>
type viewRecord = {value: unknown}
@get external record: quote => unknown = "record"
@get external combinedRecord: Lex.viewWithMedia => quote = "record"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordView: Lex.schema<quote> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordViewRecord: Lex.schema<viewRecord> = "viewRecord"

@module("#/lexicons") @scope(("app", "bsky", "feed")) external post: Lex.schema<unknown> = "post"

type parsedQuote
@get external kind: parsedQuote => string = "type"
@module("#/types/bsky/post") external parseEmbed: quote => parsedQuote = "parseEmbed"

module QuoteEmbed = {
  type props = {embed: parsedQuote, linkDisabled: bool}
  @module("#/components/Post/Embed/PostEmbed") external make: React.component<props> = "QuoteEmbed"
}

type viewImage = {
  thumb: Nullable.t<string>,
  fullsize: Nullable.t<string>,
  alt: option<string>,
  aspectRatio: Nullable.t<Lex.webAspectRatio>,
}

type imagesView = {images: array<viewImage>}
@get external fullsize: Lex.mediaItem => Nullable.t<string> = "fullsize"

@module("#/lexicons") @scope(("app", "bsky", "embed", "images"))
external imagesView: Lex.schema<imagesView> = "view"
