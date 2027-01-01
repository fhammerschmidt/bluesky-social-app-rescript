let renderItem = ({item, index}: AppList.renderInfo<ProfileModeration.view>) =>
  <ProfileCard key={ProfileModeration.did(item)} profile=item noBorder={index === 0} />

let keyExtractor = (item, _) => ProfileModeration.did(item)
let items = (page: ProfileRelationCache.repostsPage) => page.repostedBy

@react.component
let make = (~uri) => {
  let {translate} = Lingui.useLingui()
  let resolved = ResolveUri.useResolveUriQuery(Nullable.make(uri))
  let results = PostRepostedByQueries.usePostRepostedByQuery(PostRelationList.resolvedUri(resolved))
  let state = PostRelationList.useRelationList(Reposts, resolved, results, items)
  PostRelationList.render(Reposts, resolved, results, state, renderItem, keyExtractor, translate)
}
