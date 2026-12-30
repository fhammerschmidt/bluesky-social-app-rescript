type props = {results: ReactQuery.infiniteQueryResult<SearchPostsV2.page>, hideTopic?: bool}

@react.componentWithProps
let make = ({results, ?hideTopic}: props) => {
  let {translate: l} = Lingui.useLingui()
  let state = PagedSearchPostList.usePagedSearchPostList(results, #Topic)
  let hideTopic = hideTopic->Option.getOr(false)
  let renderItem = ({item, index}: AppList.renderInfo<RescriptAtproto.PostView.t>) =>
    <PostCard post=item hideTopic hideTopBorder={index === 0} />
  PagedSearchPostList.render(state, results, renderItem, () =>
    l(Lingui.msgTag`We couldn’t find any results for that topic.`)
  )
}

let \"TopicPostList" = make
