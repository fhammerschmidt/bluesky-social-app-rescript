// Read-only structural projection of the SDK-owned ViewExternal and
// associated records; no copying or representation changes.
type rgb = {r: float, g: float, b: float}
type theme = {accentRGB?: rgb, accentForegroundRGB?: rgb}
type source = {uri: Nullable.t<string>, title: string, icon?: string, theme: Nullable.t<theme>}
type strongRef = {uri: string}
type profile = {did: string, handle: string}

type t = {
  uri: string,
  title: string,
  description: string,
  thumb?: string,
  createdAt?: string,
  readingTime?: float,
  source: Nullable.t<source>,
  associatedRefs: Nullable.t<array<strongRef>>,
  associatedProfiles: Nullable.t<array<profile>>,
}
