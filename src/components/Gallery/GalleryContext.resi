type context = {
  label: string,
  itemKeys: array<string>,
  activeIndex: float,
  endIndex: float,
  revealIndex: float => unit,
}

let \"GalleryContext": React.Context.t<Null.t<context>>
let useGalleryContext: unit => context
