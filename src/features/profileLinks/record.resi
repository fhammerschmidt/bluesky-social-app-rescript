type recordRef = {uri: string, cid: string}
type linkValue = {url: string, title?: string, icon?: RescriptAtproto.BlobRef.t}
type linkRecord = {uri: string, cid: string, value: linkValue}

let filterModeratedLinkViews: (
  Nullable.t<array<ProfileLinkModeration.view>>,
  ProfileLinkModeration.options,
) => option<array<ProfileLinkModeration.view>>

let linksFromProfileView: Nullable.t<array<ProfileLinkModeration.view>> => array<
  ProfileLinkTypes.profileLink,
>

let linksFromRecords: (
  Nullable.t<array<recordRef>>,
  array<linkRecord>,
) => array<ProfileLinkTypes.profileLink>

let truncateTitle: string => string

let sameProfileLinks: (
  array<ProfileLinkTypes.profileLink>,
  array<ProfileLinkTypes.profileLink>,
) => bool
