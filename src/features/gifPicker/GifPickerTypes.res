// The provider proxy normalizes Tenor and Klipy to these existing JS shapes.
// Keep the full record, including fields that the picker only forwards.
type mediaObject = {url: string, dims: (float, float), duration: float, size: float}

type mediaFormats = {
  preview: mediaObject,
  gif: mediaObject,
  tinygif: mediaObject,
  mp4?: mediaObject,
  webm?: mediaObject,
}

type gif = {
  created: float,
  hasaudio: bool,
  id: string,
  media_formats: mediaFormats,
  tags: array<string>,
  title: string,
  content_description: string,
  itemurl: string,
  hascaption: bool,
  flags: string,
  bg_color?: string,
  url: string,
}

let aspectRatio = gif => {
  let (width, height) = gif.media_formats.tinygif.dims
  width > 0. && height > 0. ? width /. height : 1.
}

let dedupeById = items => {
  let seen = Set.make()
  items->Array.filter(item =>
    if seen->Set.has(item.id) {
      false
    } else {
      seen->Set.add(item.id)
      true
    }
  )
}

let distributeIntoColumns = (items, numColumns) => {
  let columns = Array.fromInitializer(~length=numColumns, _ => [])
  let heights = Array.fromInitializer(~length=numColumns, _ => 0.)
  items->Array.forEach(item => {
    let (w, h) = item.media_formats.tinygif.dims
    let ratio = w > 0. && h > 0. ? h /. w : 1.
    let shortest = ref(0)
    for i in 1 to numColumns - 1 {
      if heights->Array.getUnsafe(i) < heights->Array.getUnsafe(shortest.contents) {
        shortest.contents = i
      }
    }
    columns->Array.getUnsafe(shortest.contents)->Array.push(item)->ignore
    heights->Array.setUnsafe(
      shortest.contents,
      heights->Array.getUnsafe(shortest.contents) +. ratio,
    )
  })
  columns
}
