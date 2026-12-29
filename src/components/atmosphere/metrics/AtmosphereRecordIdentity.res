type kind = [#article | #publication | #gallery | #livestream]
type refsView = {associatedRefs: Nullable.t<array<PublicationUtils.strongRef>>}
@get external view: AtmosphereContent.content => refsView = "view"
@get external kind: AtmosphereContent.content => kind = "type"

let collectionForKind = kind => {
  let collections = AtmosphereContent.\"ATMOSPHERE_CONTENT_COLLECTIONS"
  switch kind {
  | #article => collections.article
  | #publication => collections.publication
  | #gallery => collections.gallery
  | #livestream => collections.livestream
  }
}
