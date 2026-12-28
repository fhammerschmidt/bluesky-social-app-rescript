module Types = ActivityRowTypes
type more = {uris: array<string>, items: array<Types.groupItem>}
type layout = {compact: array<Types.groupItem>, more?: more}

let hasImage = ({content}: Types.groupItem) =>
  switch content {
  | AtmosphereContent.Article({view}) => JsValue.isTruthy(ActivityContentFields.articleImage(view))
  | _ => true
  }

// For one or two extras, show every drawable item. Otherwise show the
// highest-ranked drawable item plus all remaining subjects (even unhydrated).
let getCardLayout = (extraUris, drawable: array<Types.groupItem>): layout =>
  if Array.length(extraUris) < 3 {
    {compact: drawable}
  } else {
    let first = drawable->Array.get(0)
    {
      compact: first->Option.mapOr([], item => [item]),
      more: {
        uris: extraUris->Array.filter(uri => Some(uri) !== first->Option.map(item => item.uri)),
        items: drawable->Array.slice(~start=1),
      },
    }
  }

let getLayout = (content: AtmosphereContent.content, extraUris, drawable) =>
  switch content {
  | Article(_) =>
    // Text-only articles always join More; keep full-list ordering.
    let textOnly =
      drawable->Array.filter(item => !hasImage(item))->Array.map(item => item.uri)->Set.fromArray
    if Set.size(textOnly) === 0 {
      Some(getCardLayout(extraUris, drawable))
    } else {
      let {compact, ?more} = getCardLayout(
        extraUris->Array.filter(uri => !Set.has(textOnly, uri)),
        drawable->Array.filter(item => !Set.has(textOnly, item.uri)),
      )
      let inMore = Set.fromArray(more->Option.mapOr([], more => more.uris))
      for uri of Set.asIterable(textOnly) {
        Set.add(inMore, uri)->ignore
      }
      Some({
        compact,
        more: {
          uris: Array.filter(extraUris, uri => Set.has(inMore, uri)),
          items: Array.filter(drawable, item => Set.has(inMore, item.uri)),
        },
      })
    }
  | Gallery(_) => Some(getCardLayout(extraUris, drawable))
  | Publication(_) =>
    Some(
      Array.length(extraUris) < 2
        ? {compact: drawable}
        : {compact: [], more: {uris: extraUris, items: drawable}},
    )
  | Livestream(_) => None
  }

let getActivityGroupLayout = row =>
  switch row {
  | Types.Warning(_) => None
  | Card({content, ?groupItems, ?subjectUris}) =>
    let items = groupItems->Option.getOr([])
    let? Some(lead) = items->Array.get(0)
    let drawable = items->Array.slice(~start=1)
    let uris = switch subjectUris {
    | Some(uris) => uris
    | None => Array.map(items, item => item.uri)
    }
    let extraUris = uris->Array.filter(uri => uri !== lead.uri)
    let? Some(layout) = getLayout(content, extraUris, drawable)
    Array.length(layout.compact) > 0 || Option.isSome(layout.more) ? Some(layout) : None
  }

@tag("type")
type moreRowImage =
  | @as("image") Image({key: string, uri: string})
  | @as("publication") PublicationImage({key: string, view: AtmosphereContent.publicationView})

let imageKey = image =>
  switch image {
  | Image({key}) | PublicationImage({key}) => key
  }

let toPublication = view => {
  let key = switch ActivityContentFields.publicationLogo(view) {
  | Some(logo) => logo
  | None =>
    ActivityContentFields.publicationAuthor(view)
    ->Option.flatMap(author => ProfileModeration.avatar(author)->Nullable.toOption)
    ->Option.getOr(ActivityContentFields.publicationUri(view))
  }
  PublicationImage({key, view})
}

let getImage = ({content}: Types.groupItem) =>
  switch content {
  | AtmosphereContent.Article({view}) =>
    switch ActivityContentFields.articleImage(view) {
    | Some(uri) if JsValue.isTruthy(uri) => Some(Image({key: uri, uri}))
    | _ => ActivityContentFields.articlePublisher(view)->Option.map(toPublication)
    }
  | Gallery({view}) =>
    view
    ->AtmosphereContent.getGalleryImage
    ->Option.flatMap(ActivityContentFields.galleryThumbnail)
    ->Option.flatMap(uri => JsValue.isTruthy(uri) ? Some(Image({key: uri, uri})) : None)
  | Publication({view}) => Some(toPublication(view))
  | Livestream(_) => None
  }

// Blurred cards cannot be clicked through from the More row. A publication
// icon or thumbnail is drawn only once, in first-seen order.
let getMoreRowImages = (items: array<Types.groupItem>) => {
  let seen = Set.make()
  items
  ->Array.filterMap(item => ProfileModeration.blur(item.moderation) ? None : getImage(item))
  ->Array.filter(image => {
    let key = imageKey(image)
    if Set.has(seen, key) {
      false
    } else {
      Set.add(seen, key)->ignore
      true
    }
  })
  ->Array.slice(~start=0, ~end=3)
}
