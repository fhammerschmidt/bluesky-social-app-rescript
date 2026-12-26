type postNumbering = Const.numbering
type sky = Const.sky

type props = {
  ref: ReactRef.t<NativeView.node>,
  post: RescriptAtproto.PostView.t,
  postNumbering: Nullable.t<postNumbering>,
  sky: sky,
  cardOnly?: bool,
  onReady?: unit => unit,
}

let \"StoryImage": React.component<props>
let make: React.component<props>
