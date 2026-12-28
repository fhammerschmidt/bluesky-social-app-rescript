module PostView = RescriptAtproto.PostView

type props = {post: PostView.t, logContext: BookmarkButton.logContext}

type haptics
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"
@send external confirm: haptics => unit = "confirm"

type quoteParams = {quote: PostView.t, logContext: [#QuotePost]}
type composer = {openComposer: quoteParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

type quoteMetricData = {
  uri: string,
  authorDid: string,
  logContext: BookmarkButton.logContext,
  feedDescriptor: Nullable.t<string>,
}

type shareMetricData = {
  uri: string,
  authorDid: string,
  logContext: BookmarkButton.logContext,
  feedDescriptor: Nullable.t<string>,
  postContext: [#feed],
}

type nativeShareMetricData = {uri: string, authorDid: string, entryPoint: [#PostMenu], os: string}

@send
external quoteMetric: (PostUi.analytics, [#"post:clickQuotePost"], quoteMetricData) => unknown =
  "metric"

@send
external shareMetric: (PostUi.analytics, [#"post:share"], shareMetricData) => unknown = "metric"

@send
external nativeShareMetric: (
  PostUi.analytics,
  [#"share:press:nativeShare"],
  nativeShareMetricData,
) => unknown = "metric"

module Item = {
  type props = {
    testID: string,
    label: string,
    disabled?: bool,
    onPress: unit => unknown,
    children: React.element,
  }

  @module("#/components/Menu") external make: React.component<props> = "Item"
}

let \"PostMenuControlItems" = React.component((props: props) => {
  let post = props.post
  let logContext = props.logContext
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let haptics = useHaptics()
  let requireAuth = SessionAuth.useRequireAuth()
  let openComposer = useOpenComposer().openComposer
  let feedItem = FeedFeedback.useFeedItemFeedback()
  let feedDescriptor = feedItem.feedDescriptor
  let via = switch feedItem.item {
  | Nullable.Value(item) => item.via
  | _ => Nullable.undefined
  }
  let repostQueue = JsArray.babelPair(
    PostActionUtils.usePostRepostMutationQueue(post, via, feedDescriptor, logContext),
  )
  let queueRepost = JsArray.pairFirst(repostQueue)
  let queueUnrepost = JsArray.pairSecond(repostQueue)
  let bookmark = BookmarkButton.usePostBookmark({post, logContext, entryPoint: #PostMenu})
  let isBookmarked = PostActionUtils.isBookmarkedValue(bookmark)
  let toggleBookmark = PostActionUtils.toggleBookmarkValue(bookmark)
  let isReposted = JsValue.isTruthy(PostActionUtils.viewerValue(post, PostView.repost))
  let embeddingDisabled = JsValue.isTruthy(
    PostActionUtils.viewerValue(post, viewer => viewer.PostView.embeddingDisabled),
  )
  let isBlocked = PostActionUtils.isBlocked(post)
  let showBlockedToast = () => PostActionUtils.warn(translate)
  let onRepost = NativeControl.createSelectedAwaitGuard(() => {
    if isBlocked {
      showBlockedToast()
      None
    } else {
      Some({
        start: () =>
          if isReposted {
            queueUnrepost()
          } else {
            confirm(haptics)
            PostActionUtils.sendRaw(
              feedItem,
              Nullable.make("app.bsky.feed.defs#interactionRepost"),
            )->ignore
            queueRepost()
          },
        onSuccess: () =>
          if isReposted {
            RescriptUi.Toast.showDefault(
              React.string(
                translate(
                  Lingui.msg({message: "Repost removed", context: "Toast after undoing a repost"}),
                ),
              ),
            )
          } else {
            RescriptUi.Toast.showRaw(
              JsValue.toUnknown(
                translate(Lingui.msg({message: "Reposted", context: "Toast after reposting"})),
              ),
              {kind: #success},
            )
          },
        onFailure: PostActionUtils.onQueueFailure,
      })
    }
  })
  let onQuote = () => {
    if isBlocked {
      showBlockedToast()
    } else {
      confirm(haptics)
      PostActionUtils.sendRaw(
        feedItem,
        Nullable.make("app.bsky.feed.defs#interactionQuote"),
      )->ignore
      quoteMetric(
        analytics,
        #"post:clickQuotePost",
        {
          uri: PostView.uri(post),
          authorDid: ProfileModeration.did(PostModeration.author(post)),
          logContext,
          feedDescriptor,
        },
      )->ignore
      openComposer({quote: post, logContext: #QuotePost})->ignore
    }
    JsValue.toUnknown()
  }
  let onShare = () => {
    shareMetric(
      analytics,
      #"post:share",
      {
        uri: PostView.uri(post),
        authorDid: ProfileModeration.did(PostModeration.author(post)),
        logContext,
        feedDescriptor,
        postContext: #feed,
      },
    )->ignore
    if ShareMenuItemsUi.isWeb {
      ShareMenuItemsUi.uriMetric(
        analytics,
        #"share:press:copyLink",
        {uri: PostView.uri(post)},
      )->ignore
    } else {
      nativeShareMetric(
        analytics,
        #"share:press:nativeShare",
        {
          uri: PostView.uri(post),
          authorDid: ProfileModeration.did(PostModeration.author(post)),
          entryPoint: #PostMenu,
          os: NativeApi.Platform.os,
        },
      )->ignore
    }
    let rkey = RescriptAtproto.AtUri.rkey(RescriptAtproto.AtUri.make(PostView.uri(post)))
    Sharing.shareUrl(
      UrlHelpers.toShareUrl(PostUi.makeProfileLink(PostModeration.author(post), ["post", rkey])),
    )->ignore
    PostActionUtils.sendRaw(feedItem, Nullable.make("app.bsky.feed.defs#interactionShare"))->ignore
  }
  let onBookmark = async () => {
    if (await toggleBookmark()) === Some(#saved) {
      RescriptUi.Toast.showRaw(
        JsValue.toUnknown(translate(Lingui.msgTag`Added to saved posts`)),
        {kind: #success},
      )
    }
  }
  let repostLabel = isReposted
    ? translate(Lingui.msgTag`Undo repost`)
    : translate(Lingui.msg({message: "Repost", context: "action"}))
  let quoteLabel = embeddingDisabled
    ? translate(Lingui.msgTag`Quote posts disabled`)
    : translate(Lingui.msgTag`Quote post`)
  let shareLabel = ShareMenuItemsUi.isWeb
    ? translate(Lingui.msgTag`Copy link to post`)
    : translate(Lingui.msgTag`Share`)
  let bookmarkLabel = isBookmarked
    ? translate(Lingui.msgTag`Remove from saved posts`)
    : translate(Lingui.msgTag`Add to saved posts`)
  <>
    <ConvoUi.Group>
      <Item
        testID="postDropdownRepostBtn"
        label=repostLabel
        onPress={() =>
          requireAuth(() => {
            onRepost()->ignore
            JsValue.toUnknown()
          })}
      >
        <ConvoUi.ItemText>{React.string(repostLabel)}</ConvoUi.ItemText>
        <ShareMenuItemsUi.ItemIcon
          icon=SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded" position=#right
        />
      </Item>
      <Item
        testID="postDropdownQuoteBtn"
        label=quoteLabel
        disabled=embeddingDisabled
        onPress={() => requireAuth(onQuote)}
      >
        <ConvoUi.ItemText>{React.string(quoteLabel)}</ConvoUi.ItemText>
        <ShareMenuItemsUi.ItemIcon
          icon=SvgIconQuote.\"CloseQuote_Stroke2_Corner1_Rounded" position=#right
        />
      </Item>
      <Item
        testID="postDropdownSharePostBtn"
        label=shareLabel
        onPress={() => {
          onShare()
          JsValue.toUnknown()
        }}
      >
        <ConvoUi.ItemText>{React.string(shareLabel)}</ConvoUi.ItemText>
        <ShareMenuItemsUi.ItemIcon
          icon={ShareMenuItemsUi.isWeb
            ? SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
            : SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
          position=#right
        />
      </Item>
      <Item
        testID="postDropdownBookmarkBtn"
        label=bookmarkLabel
        onPress={() =>
          requireAuth(() => {
            onBookmark()->ignore
            JsValue.toUnknown()
          })}
      >
        <ConvoUi.ItemText>{React.string(bookmarkLabel)}</ConvoUi.ItemText>
        <ShareMenuItemsUi.ItemIcon
          icon={isBookmarked
            ? SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded"
            : SvgIconBookmark.\"Bookmark_Stroke2_Corner0_Rounded"}
          position=#right
        />
      </Item>
    </ConvoUi.Group>
    <ConvoUi.Divider />
  </>
})

let make = \"PostMenuControlItems"
