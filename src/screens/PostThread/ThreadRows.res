type item = ThreadPaging.item
@get external onPress: item => unit => unit = "onPress"

type postItem = {
  uri: string,
  depth: float,
  value: ThreadPostPresentation.value,
  moderation: ProfileModeration.decision,
  ui: ThreadPostPresentation.ui,
}

external asPost: item => postItem = "%identity"
external asUnauthenticated: item => ThreadItemPostNoUnauthenticated.item = "%identity"
external asReadMore: item => ThreadItemReadMore.item = "%identity"
external asReadMoreUp: item => ThreadItemReadMoreUp.item = "%identity"

type state = {view: [#tree | #linear], sort: string, otherItemsVisible: bool}
type threadgate = {record: Nullable.t<PostPresentationUi.threadgateRecord>}
type data = {items: array<item>, threadgate: Nullable.t<threadgate>}
type thread = {state: state, data: data}
type row = {item: item, index: float}

let threadgateRecord = thread =>
  switch thread.data.threadgate {
  | Nullable.Value(gate) =>
    let record = gate.record
    switch record {
    | Nullable.Value(_) => record
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }

@obj
external postProps: (
  ~item: ThreadPostPresentation.item,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~overrides: ThreadPostPresentation.overrides,
  ~onPostSuccess: ThreadPostPresentation.onPostSuccess,
) => ThreadPostPresentation.props = ""

@obj
external anchorProps: (
  ~item: ThreadAnchorUi.item,
  ~showViewCount: bool,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~onPostSuccess: ThreadPostPresentation.onPostSuccess,
) => ThreadItemAnchor.props = ""

let renderItem = (
  {item, index}: row,
  thread,
  optimisticOnPostReply,
  onReplyToAnchor,
  gtMobile,
  anchorFeedItem,
  showViewCount,
  anchorRef,
  setDeferParents,
) =>
  switch item.kind {
  | "threadPost" =>
    let post = asPost(item)
    if post.depth < 0.0 {
      React.jsx(
        ThreadItemPost.make,
        postProps(
          ~item=post :> ThreadPostPresentation.item,
          ~threadgateRecord=threadgateRecord(thread),
          ~overrides={topBorder: index == 0.0},
          ~onPostSuccess=optimisticOnPostReply,
        ),
      )
    } else if post.depth == 0.0 {
      // The marker key forces native layout to fire whenever view/sort changes.
      <NativeView.Collapsable collapsable=false>
        <NativeView.RefLayoutMarker
          key={post.uri ++ (thread.state.view :> string) ++ thread.state.sort}
          ref=anchorRef
          onLayout={() => setDeferParents(false)}
        />
        {React.jsx(
          FeedFeedback.\"FeedItemProvider",
          {
            value: anchorFeedItem,
            children: React.jsx(
              ThreadItemAnchor.make,
              anchorProps(
                ~item=post :> ThreadAnchorUi.item,
                ~showViewCount,
                ~threadgateRecord=threadgateRecord(thread),
                ~onPostSuccess=optimisticOnPostReply,
              ),
            ),
          },
        )}
      </NativeView.Collapsable>
    } else {
      let props = postProps(
        ~item=post :> ThreadPostPresentation.item,
        ~threadgateRecord=threadgateRecord(thread),
        ~overrides={moderation: thread.state.otherItemsVisible && post.depth > 0.0},
        ~onPostSuccess=optimisticOnPostReply,
      )
      thread.state.view == #tree
        ? React.jsx(ThreadItemTreePost.make, props)
        : React.jsx(ThreadItemPost.make, props)
    }
  | "threadPostNoUnauthenticated" =>
    if ThreadPaging.depth(item) < 0.0 {
      <ThreadItemPostNoUnauthenticated item={asUnauthenticated(item)} />
    } else if ThreadPaging.depth(item) == 0.0 {
      <ThreadItemAnchorNoUnauthenticated />
    } else {
      React.null
    }
  | "readMore" =>
    <ThreadItemReadMore
      item={asReadMore(item)} view={thread.state.view == #tree ? #tree : #linear}
    />
  | "readMoreUp" => <ThreadItemReadMoreUp item={asReadMoreUp(item)} />
  | "threadPostBlocked" => <ThreadItemPostTombstone kind=#blocked />
  | "threadPostNotFound" => <ThreadItemPostTombstone kind=#"not-found" />
  | "replyComposer" =>
    <NativeView>
      {gtMobile ? <ThreadComposePrompt onPressCompose=onReplyToAnchor /> : ReactElements.falseNode}
    </NativeView>
  | "showOtherReplies" => <ThreadItemShowOtherReplies onPress={onPress(item)} />
  | "skeleton" =>
    switch ThreadPaging.skeletonItem(item) {
    | "anchor" => React.jsx(ThreadItemAnchor.\"ThreadItemAnchorSkeleton", {})
    | "reply" =>
      thread.state.view == #linear
        ? React.jsx(ThreadItemPost.\"ThreadItemPostSkeleton", {index: index})
        : React.jsx(ThreadItemTreePost.\"ThreadItemTreePostSkeleton", {index: index})
    | "replyComposer" => <ThreadItemReplyComposer />
    | _ => React.null
    }
  | _ => React.null
  }
