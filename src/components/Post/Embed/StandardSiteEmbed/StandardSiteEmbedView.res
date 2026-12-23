// Read-only structural projection of the SDK-owned ViewExternal and
// associated records; no copying or representation changes.
type source = {uri: Nullable.t<string>}
type strongRef = {uri: string}
type profile = {did: string, handle: string}

type t = {
  uri: string,
  source: Nullable.t<source>,
  associatedRefs: Nullable.t<array<strongRef>>,
  associatedProfiles: Nullable.t<array<profile>>,
}
