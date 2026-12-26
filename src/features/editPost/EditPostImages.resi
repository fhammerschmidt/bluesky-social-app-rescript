let hasImagesEmbed: Nullable.t<LexiconBindings.viewEmbed> => bool
let getQuoteEmbed: Nullable.t<LexiconBindings.viewEmbed> => Nullable.t<LexiconBindings.viewEmbed>

type props = {
  images: array<EditPostUtil.editableImage>,
  alts: array<string>,
  onChangeAlt: (int, string) => unit,
}

let \"EditPostImages": React.component<props>
let make: React.component<props>
