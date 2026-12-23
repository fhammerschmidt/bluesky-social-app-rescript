module Lingui = Bindings.Lingui
type fieldLabel = {title: string, label: string}

type labels = {
  authors: fieldLabel,
  mentions: fieldLabel,
  tags: fieldLabel,
  domains: fieldLabel,
  urls: fieldLabel,
}

let useFilterFieldLabels = () => {
  let {translate: l} = Lingui.useLingui()
  let hashtags = [
    "bluesky atproto",
    l(
      Lingui.msg({
        message: "bloomscrolling booksky",
        comment: "Advanced search: Examples of hashtags",
      }),
    ),
  ]
  let (hashtagIndex, _) = React.useState(() =>
    Math.floor(Math.random() *. Float.fromInt(hashtags->Array.length))->Int.fromFloat
  )
  {
    authors: {
      title: l(Lingui.msg({message: "From these people", comment: "Advanced search filter"})),
      label: "bsky.app atproto.com",
    },
    mentions: {
      title: l(
        Lingui.msg({message: "Mentions of these people", comment: "Advanced search filter"}),
      ),
      label: "bsky.app atproto.com",
    },
    tags: {
      title: l(Lingui.msg({message: "These hashtags", comment: "Advanced search filter"})),
      label: hashtags->Array.getUnsafe(hashtagIndex),
    },
    domains: {
      title: l(Lingui.msg({message: "These domains", comment: "Advanced search filter"})),
      label: "bsky.app atproto.com",
    },
    urls: {
      title: l(Lingui.msg({message: "These URLs", comment: "Advanced search filter"})),
      label: "https://bsky.app https://atproto.com",
    },
  }
}

@get_index external labelOf: (labels, AdvancedSearchUtils.filterField) => fieldLabel = ""
