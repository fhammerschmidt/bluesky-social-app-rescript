type result = {
  getRecents: unit => array<GifPickerTypes.gif>,
  addRecent: GifPickerTypes.gif => unit,
  hasRecents: bool,
}

let useRecentGifs: unit => result
