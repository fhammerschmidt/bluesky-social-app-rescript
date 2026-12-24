type layout = {
  title: string,
  overlayColor: string,
  textColor: string,
  image: string,
  blurhash: string,
}

type layouts = {wide: layout, compact: layout}
type feed = {id: string, preview: bool, title: string, url: string, layouts: layouts}
type metricContext = [#explore | #discover | #sidebar | #settings]

type events = {feeds: array<feed>}
