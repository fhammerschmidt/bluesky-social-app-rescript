type logContext = [#FeedItem | #PostThreadItem | #Post | #ImmersiveVideo]
type entryPoint = [#BookmarkButton | #PostMenu | #ShareMenu]

type props = {
  post: RescriptAtproto.PostView.t,
  big?: Null.t<bool>,
  logContext: logContext,
  hitSlop?: NativeEvents.insets,
}

type bookmarkProps = {
  post: RescriptAtproto.PostView.t,
  logContext: logContext,
  entryPoint: entryPoint,
}

type saved = [#saved]
type result = {isBookmarked: bool, toggleBookmark: unit => promise<option<saved>>}
let usePostBookmark: bookmarkProps => result
let \"BookmarkButton": React.component<props>
let make: React.component<props>
