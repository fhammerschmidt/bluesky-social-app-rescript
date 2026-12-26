type props = {
  post: RescriptAtproto.PostView.t,
  postNumbering: Nullable.t<Const.numbering>,
  text: string,
  record: Nullable.t<PostPresentationUi.postRecord>,
  sky: Const.sky,
  mediaScale: float,
  onMediaLayout: float => unit,
}

let \"StoryCard": React.component<props>
let make: React.component<props>
