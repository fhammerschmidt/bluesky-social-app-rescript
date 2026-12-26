let getThreadgateRecord: Nullable.t<PostPresentationUi.threadgateView> => Nullable.t<
  PostPresentationUi.threadgateRecord,
>

let getRootPostAtUri: RescriptAtproto.PostView.t => Nullable.t<RescriptAtproto.AtUri.t>
let getPostRecord: RescriptAtproto.PostView.t => PostPresentationUi.postRecord

type metadataInput = {
  item: ThreadQueryModel.apiItem,
  prevItem: Nullable.t<ThreadQueryModel.apiItem>,
  nextItem: Nullable.t<ThreadQueryModel.apiItem>,
  parentMetadata: Nullable.t<ThreadQueryModel.metadata>,
}

let getTraversalMetadata: metadataInput => ThreadQueryModel.metadata

let storeTraversalMetadata: (
  Map.t<string, ThreadQueryModel.metadata>,
  ThreadQueryModel.metadata,
) => unit

let getThreadPostUI: ThreadQueryModel.metadata => ThreadQueryModel.postUi

type restrictedInput = {
  depth: float,
  prevItemDepth: Nullable.t<float>,
  nextItemDepth: Nullable.t<float>,
}

let getThreadPostNoUnauthenticatedUI: restrictedInput => ThreadQueryModel.restrictedUi
