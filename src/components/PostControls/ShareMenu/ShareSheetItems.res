module PostView = RescriptAtproto.PostView

type props = ShareMenuTypes.props
@get external rawNumbering: props => Nullable.t<ThreadItemPostNumber.numbering> = "postNumbering"
@get external rawOnShare: props => unit => unknown = "onShare"
@get external rawIndex: ThreadItemPostNumber.numbering => Nullable.t<float> = "opThreadPostIndex"
@get external rawCount: ThreadItemPostNumber.numbering => Nullable.t<float> = "opThreadPostCount"

@get external isBookmarkedValue: BookmarkButton.result => bool = "isBookmarked"

@get
external toggleBookmarkValue: BookmarkButton.result => unit => promise<
  option<BookmarkButton.saved>,
> = "toggleBookmark"

type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type mode = [#story | #image]

type imageParams = {
  name: string,
  rkey: string,
  mode: mode,
  opThreadPostIndex: Nullable.t<float>,
  opThreadPostCount: Nullable.t<float>,
}

@send external navigateImage: (navigation, [#PostImage], imageParams) => unit = "navigate"
type imageMetricData = {uri: string, authorDid: string, mode: mode}

@send
external imageMetric: (PostUi.analytics, [#"share:press:postImage"], imageMetricData) => unknown =
  "metric"

@module("#/state/queries/post")
external precachePost: (ReactQuery.client, string, PostView.t) => unknown = "precachePost"

let \"ShareSheetItems" = React.component((props: props) => {
  let post = props.post
  let postNumbering = rawNumbering(props)
  let onShare = rawOnShare(props)
  let logContext = props.logContext
  let {hasSession} = ChatInviteUi.useSession()
  let {translate} = Lingui.useLingui()
  let devModeEnabled = JsArray.BabelHead.read(
    JsArray.BabelHead.fromPair(LiveEventContextUi.useDevMode()),
  )
  let queryClient = ReactQuery.useQueryClient()
  let navigation = useNavigation()
  let analytics = PostUi.useAnalytics()
  let postUri = PostView.uri(post)
  let postAuthor = ProfileShadow.useProfileShadow(PostModeration.author(post))
  let bookmark = BookmarkButton.usePostBookmark({
    post,
    logContext,
    entryPoint: #ShareMenu,
  })
  let isBookmarked = isBookmarkedValue(bookmark)
  let toggleBookmark = toggleBookmarkValue(bookmark)
  let href = React.useMemo2(() => {
    let uri = RescriptAtproto.AtUri.make(postUri)
    PostUi.makeProfileLink(postAuthor, ["post", RescriptAtproto.AtUri.rkey(uri)])
  }, (postUri, postAuthor))
  let hideInPWI = PostControlUtils.isPostLoggedInOnly(post)
  let subject = ShareSheetUi.postSubject(
    ~\"type"=#post,
    ~uri=postUri,
    ~authorDid=ProfileModeration.did(postAuthor),
    ~url=UrlHelpers.toShareUrl(href),
    ~title=translate(
      Lingui.msg({
        message: Lingui.macroTemplate`Post by @${Lingui.Text(
          PostUi.handle(postAuthor),
        )} on Bluesky`,
        comment: "Prefilled subject line when sharing a post to email or Reddit",
      }),
    ),
    ~loggedInOnlyNotice=hideInPWI
      ? Nullable.make(translate(Lingui.msgTag`This post is only visible to logged-in users.`))
      : Nullable.undefined,
    ~chatEmbed=postUri,
  )
  let canShareImage = UseCanSharePostImage.useCanSharePostImage(post)
  let canShareStory = UseInstagramStoryAvailable.useInstagramStoryAvailable({
    enabled: canShareImage,
  })
  let numberingValue = read =>
    switch postNumbering {
    | Nullable.Value(numbering) => read(numbering)
    | _ => Nullable.undefined
    }
  let openPostImage = mode => {
    imageMetric(
      analytics,
      #"share:press:postImage",
      {uri: postUri, authorDid: ProfileModeration.did(postAuthor), mode},
    )->ignore
    onShare()->ignore
    navigateImage(
      navigation,
      #PostImage,
      {
        name: ProfileModeration.did(postAuthor),
        rkey: RescriptAtproto.AtUri.rkey(RescriptAtproto.AtUri.make(postUri)),
        mode,
        opThreadPostIndex: numberingValue(rawIndex),
        opThreadPostCount: numberingValue(rawCount),
      },
    )
  }
  let appTiles: array<ShareSheetUi.appTile> = canShareStory
    ? [
        {
          id: "instagramStory",
          label: translate(
            Lingui.msg({
              message: "Story",
              comment: "Share menu tile with the Instagram logo that shares the post to an Instagram story",
            }),
          ),
          accessibilityLabel: translate(Lingui.msgTag`Share to Instagram Story`),
          appearance: ShareSheetUi.instagramAppearance,
          before: "facebook",
          onPress: () => openPostImage(#story),
        },
      ]
    : []
  let imageActions: array<ShareSheetUi.action> = canShareImage
    ? [
        {
          id: "shareAsImage",
          label: translate(
            Lingui.msg({
              message: "As image",
              comment: "Share menu item that turns the post into a picture to share or save",
            }),
          ),
          accessibilityLabel: translate(Lingui.msgTag`Share as image`),
          icon: SvgIconImage.\"Image_Stroke2_Corner2_Rounded",
          onPress: () => openPostImage(#image),
        },
      ]
    : []
  let saveActions: array<ShareSheetUi.action> = hasSession
    ? [
        {
          id: "save",
          label: isBookmarked
            ? translate(
                Lingui.msg({
                  message: "Saved",
                  comment: "Share menu toggle label once the post is in saved posts; tapping again removes it",
                }),
              )
            : translate(
                Lingui.msg({
                  message: "Save",
                  comment: "Share menu toggle that adds the post to saved posts",
                }),
              ),
          accessibilityLabel: isBookmarked
            ? translate(Lingui.msgTag`Remove from saved posts`)
            : translate(Lingui.msgTag`Add to saved posts`),
          icon: isBookmarked
            ? SvgIconBookmark.\"Bookmark_Filled_Corner0_Rounded"
            : SvgIconBookmark.\"Bookmark_Stroke2_Corner0_Rounded",
          active: isBookmarked,
          stayOpen: true,
          onPress: () => toggleBookmark()->ignore,
        },
      ]
    : []
  let actions = Array.concat(saveActions, imageActions)
  let onShareATURI = () => Sharing.simpleShareText(postUri)->ignore
  let onShareAuthorDID = () => Sharing.simpleShareText(ProfileModeration.did(postAuthor))->ignore
  <ShareSheetUi.Outer
    subject
    actions
    appTiles
    onShare
    onBeforeSendToChat={() => precachePost(queryClient, postUri, post)}
  >
    {if devModeEnabled {
      <ConvoUi.Group>
        <ConvoUi.Item
          testID="postAtUriShareBtn"
          label={translate(Lingui.msgTag`Share post at:// URI`)}
          onPress=onShareATURI
        >
          <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Share post at:// URI`)}</ConvoUi.ItemText>
          <ShareMenuItemsUi.ItemIcon
            icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded" position=#right
          />
        </ConvoUi.Item>
        <ConvoUi.Item
          testID="postAuthorDIDShareBtn"
          label={translate(Lingui.msgTag`Share author DID`)}
          onPress=onShareAuthorDID
        >
          <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Share author DID`)}</ConvoUi.ItemText>
          <ShareMenuItemsUi.ItemIcon
            icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded" position=#right
          />
        </ConvoUi.Item>
      </ConvoUi.Group>
    } else {
      ReactElements.FalsyChild.make(JsValue.toUnknown(devModeEnabled))
    }}
  </ShareSheetUi.Outer>
})

let make = \"ShareSheetItems"
