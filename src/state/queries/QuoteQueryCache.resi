type page = {posts: array<RescriptAtproto.PostView.t>, cursor: option<string>}
type sort = [#latest | #top]
let key: (string, sort) => array<string>
let select: ReactQuery.infiniteData<page> => ReactQuery.infiniteData<page>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>

let findAllPostsInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<RescriptAtproto.PostView.t, unit, unit>
