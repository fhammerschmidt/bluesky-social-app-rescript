let germKey = "germ"

@tag("type")
type item =
  | @as("germ") Germ({key: string})
  | @as("link") Link({key: string, link: ProfileLinkTypes.profileLink})

let buildProfileRow = (links: array<ProfileLinkTypes.profileLink>, hasGerm) => {
  let items = links->Array.map(link => Link({key: link.url, link}))
  if hasGerm {
    items->Array.push(Germ({key: germKey}))
  }
  items
}

let reorderLinks = (keys, links: array<ProfileLinkTypes.profileLink>) => {
  let byUrl = links->Array.map(link => (link.url, link))->Map.fromArray
  keys->Array.flatMap(key =>
    switch byUrl->Map.get(key) {
    | Some(link) => [link]
    | None => []
    }
  )
}
