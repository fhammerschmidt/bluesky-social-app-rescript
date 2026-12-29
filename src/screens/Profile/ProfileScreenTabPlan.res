type tab = Labels | Lists | Posts | Replies | Media | Videos | Likes | Feeds | StarterPacks

type visibility = {
  hasLabeler: bool,
  showReplies: bool,
  isMe: bool,
  showFeeds: bool,
  showStarterPacks: bool,
  showLists: bool,
}

// Labeler lists sit beside Labels; ordinary lists follow the other profile tabs.
let visible = (
  {hasLabeler, showReplies, isMe, showFeeds, showStarterPacks, showLists}: visibility,
) =>
  [
    hasLabeler ? Some(Labels) : None,
    showLists && hasLabeler ? Some(Lists) : None,
    Some(Posts),
    showReplies ? Some(Replies) : None,
    !hasLabeler ? Some(Media) : None,
    !hasLabeler ? Some(Videos) : None,
    isMe ? Some(Likes) : None,
    showFeeds ? Some(Feeds) : None,
    showStarterPacks ? Some(StarterPacks) : None,
    showLists && !hasLabeler ? Some(Lists) : None,
  ]->Array.filterMap(value => value)

let routeName = tab =>
  switch tab {
  | Posts => Some("posts")
  | Replies => Some("replies")
  | Media => Some("media")
  | Videos => Some("videos")
  | Feeds => Some("feeds")
  | StarterPacks => Some("starter-packs")
  | Lists => Some("lists")
  | Labels | Likes => None
  }

let initialPage = (tabs, routeTab) =>
  switch routeTab {
  | Some(name) =>
    let index = tabs->Array.findIndex(tab => routeName(tab) === Some(name))
    index < 0 ? 0 : index
  | None => 0
  }

let title = (translate, tab) =>
  switch tab {
  | Labels => translate(Lingui.msgTag`Labels`)
  | Lists => translate(Lingui.msgTag`Lists`)
  | Posts => translate(Lingui.msgTag`Posts`)
  | Replies => translate(Lingui.msgTag`Replies`)
  | Media => translate(Lingui.msgTag`Media`)
  | Videos => translate(Lingui.msgTag`Videos`)
  | Likes => translate(Lingui.msgTag`Likes`)
  | Feeds => translate(Lingui.msgTag`Feeds`)
  | StarterPacks => translate(Lingui.msgTag`Starter Packs`)
  }
