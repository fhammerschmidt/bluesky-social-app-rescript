type feedData
let generatorData: RescriptAtproto.FeedView.t => feedData
let listData: RescriptAtproto.Graph.listView => feedData

type props = {
  feedUri: string,
  feedData?: feedData,
  style?: Bindings.NativeStyle.t,
  showSaveBtn?: bool,
  showDescription?: bool,
  showLikes?: bool,
  pinOnSave?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
}

type withoutDataProps = {
  feedUri: string,
  style?: Bindings.NativeStyle.t,
  showSaveBtn?: bool,
  showDescription?: bool,
  showLikes?: bool,
  pinOnSave?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
}

type loadedProps = {
  feedUri: string,
  feed?: Nullable.t<FeedSourceInfo.t>,
  style?: Bindings.NativeStyle.t,
  showDescription?: bool,
  showLikes?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
  error?: Bindings.JsPromise.reason,
}

let make: React.component<props>
let \"FeedSourceCard": React.component<props>
let \"FeedSourceCardWithoutData": React.component<withoutDataProps>
let \"FeedSourceCardLoaded": React.component<loadedProps>
