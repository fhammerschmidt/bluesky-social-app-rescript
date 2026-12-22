let germKey: string

@tag("type")
type item =
  | @as("germ") Germ({key: string})
  | @as("link") Link({key: string, link: ProfileLinkTypes.profileLink})

let buildProfileRow: (array<ProfileLinkTypes.profileLink>, bool) => array<item>

let reorderLinks: (
  array<string>,
  array<ProfileLinkTypes.profileLink>,
) => array<ProfileLinkTypes.profileLink>
