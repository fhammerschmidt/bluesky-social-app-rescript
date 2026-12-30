let renderItem = ({item, index}: AppList.renderInfo<ProfileRelationCache.like>) =>
  <ProfileCard key={ProfileModeration.did(item.actor)} profile=item.actor noBorder={index === 0} />

let keyExtractor = (item: ProfileRelationCache.like, _) => ProfileModeration.did(item.actor)
let items = (page: ProfileRelationCache.likesPage) => page.likes

@react.component
let make = (~uri) => {
  let {translate} = Lingui.useLingui()
  let resolved = ResolveUri.useResolveUriQuery(Nullable.make(uri))
  let results = PostLikedByQueries.useLikedByQuery(PostRelationList.resolvedUri(resolved))
  let state = PostRelationList.useRelationList(Likes, resolved, results, items)
  PostRelationList.render(Likes, resolved, results, state, renderItem, keyExtractor, translate)
}
