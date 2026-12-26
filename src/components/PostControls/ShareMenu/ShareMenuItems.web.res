type props = {
  testID: string,
  post: RescriptAtproto.PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  style?: NativeStyle.t,
  hitSlop?: NativeEvents.hitSlop,
  size?: [#lg | #md | #sm],
  timestamp: string,
  threadgateRecord?: PostPresentationUi.threadgateRecord,
  postNumbering?: ThreadItemPostNumber.numbering,
  onShare: unit => unit,
  logContext: BookmarkButton.logContext,
}

@obj
external rawProps: (
  ~testID: string,
  ~post: RescriptAtproto.PostView.t,
  ~record: PostPresentationUi.postRecord,
  ~richText: SdkRichText.t,
  ~timestamp: string,
  ~threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  ~postNumbering: Nullable.t<ThreadItemPostNumber.numbering>,
  ~onShare: unit => unknown,
  ~logContext: BookmarkButton.logContext,
) => props = ""

module PostView = RescriptAtproto.PostView
@get external rawOnShare: props => unit => unknown = "onShare"

let \"ShareMenuItems" = React.component((props: props) => {
  let post = props.post
  let record = props.record
  let timestamp = props.timestamp
  let onShareProp = rawOnShare(props)
  let analytics = PostUi.useAnalytics()
  let {hasSession} = ChatInviteUi.useSession()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let {translate} = Lingui.useLingui()
  let navigation = ShareMenuItemsUi.useNavigation()
  let embedPostControl = BadgeUi.useDialogControl()
  let sendViaChatControl = BadgeUi.useDialogControl()
  let devModeEnabled = JsArray.pairFirst(LiveEventContextUi.useDevMode())
  let ageAssurance = ModerationScreenUi.useAgeAssurance()
  let postUri = PostView.uri(post)
  let postCid = PostView.cid(post)
  let postAuthor = ProfileShadow.useProfileShadow(PostModeration.author(post))
  let href = React.useMemo2(() => {
    let uri = RescriptAtproto.AtUri.make(postUri)
    PostUi.makeProfileLink(postAuthor, ["post", RescriptAtproto.AtUri.rkey(uri)])
  }, (postUri, postAuthor))
  let hideInPWI = PostControlUtils.isPostLoggedInOnly(post)
  let onCopyLink = () => {
    ShareMenuItemsUi.uriMetric(analytics, #"share:press:copyLink", {uri: postUri})->ignore
    let url = UrlHelpers.toShareUrl(href)
    Sharing.shareUrl(url)->ignore
    onShareProp()->ignore
  }
  let onSelectChatToShareTo = conversation => {
    ShareMenuItemsUi.authorMetric(
      analytics,
      #"share:press:dmSelected",
      {uri: postUri, authorDid: ProfileModeration.did(postAuthor)},
    )->ignore
    ShareMenuItemsUi.navigateChat(
      navigation,
      #MessagesConversation,
      {conversation, embed: postUri, embedSource: #chatSearch},
    )
  }
  let canEmbed = ShareMenuItemsUi.isWeb && gtMobile && !hideInPWI
  let canShareVia = ShareMenuItemsUi.isWeb && gtMobile && BrowserSharing.hasShareFunction()
  let onShareVia = () => {
    ShareMenuItemsUi.pressMetric(
      analytics,
      #"share:press:nativeShare",
      {
        uri: postUri,
        authorDid: ProfileModeration.did(postAuthor),
        entryPoint: #ShareMenu,
        os: NativeApi.Platform.os,
      },
    )->ignore
    let url = UrlHelpers.toShareUrl(href)
    let logResult = status =>
      ShareMenuItemsUi.resultMetric(
        analytics,
        #"share:nativeShare:result",
        {
          uri: postUri,
          authorDid: ProfileModeration.did(postAuthor),
          entryPoint: #ShareMenu,
          status,
        },
      )->ignore
    BrowserSharing.share(BrowserSharing.navigator, {url: url})
    ->JsPromise.thenWithRejection(
      () => logResult(#shared),
      reason => {
        if BrowserSharing.isAbortError(reason) {
          logResult(#dismissed)
        } else {
          logResult(#failed)
          Sharing.shareUrl(url)->ignore
        }
      },
    )
    ->ignore
    onShareProp()->ignore
  }
  let onShareATURI = () => Sharing.simpleShareText(postUri)->ignore
  let onShareAuthorDID = () => Sharing.simpleShareText(ProfileModeration.did(postAuthor))->ignore
  let copyLinkItem =
    <ConvoUi.Item
      testID="postDropdownShareBtn"
      label={translate(Lingui.msgTag`Copy link to post`)}
      onPress=onCopyLink
    >
      <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Copy link to post`)}</ConvoUi.ItemText>
      <ShareMenuItemsUi.ItemIcon
        icon=SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded" position=#right
      />
    </ConvoUi.Item>
  <>
    <ConvoUi.Outer>
      {!hideInPWI ? copyLinkItem : ReactElements.falseNode}
      {if hasSession && ageAssurance.state.access == ageAssurance.access["Full"] {
        <ConvoUi.Item
          testID="postDropdownSendViaDMBtn"
          label={translate(Lingui.msgTag`Send via chat`)}
          onPress={() => {
            ShareMenuItemsUi.authorMetric(
              analytics,
              #"share:press:openDmSearch",
              {uri: postUri, authorDid: ProfileModeration.did(postAuthor)},
            )->ignore
            BadgeUi.openDialog(sendViaChatControl)
          }}
        >
          <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Send via chat`)}</ConvoUi.ItemText>
          <ShareMenuItemsUi.ItemIcon
            icon=SvgIconPaperPlane.\"PaperPlane_Stroke2_Corner0_Rounded" position=#right
          />
        </ConvoUi.Item>
      } else {
        ReactElements.falseNode
      }}
      {if canEmbed {
        <ConvoUi.Item
          testID="postDropdownEmbedBtn"
          label={translate(Lingui.msgTag`Embed post`)}
          onPress={() => {
            ShareMenuItemsUi.uriMetric(analytics, #"share:press:embed", {uri: postUri})->ignore
            BadgeUi.openDialog(embedPostControl)
          }}
        >
          <ConvoUi.ItemText>{React.string(translate(Lingui.msgTag`Embed post`))}</ConvoUi.ItemText>
          <ShareMenuItemsUi.ItemIcon
            icon=SvgIconCodeBrackets.\"CodeBrackets_Stroke2_Corner0_Rounded" position=#right
          />
        </ConvoUi.Item>
      } else {
        ReactElements.falseNode
      }}
      {if canShareVia {
        <ConvoUi.Item
          testID="postDropdownShareViaBtn"
          label={translate(Lingui.msgTag`Share via…`)}
          onPress=onShareVia
        >
          <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Share via…`)}</ConvoUi.ItemText>
          <ShareMenuItemsUi.ItemIcon
            icon=SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded"
            position=#right
          />
        </ConvoUi.Item>
      } else {
        ReactElements.falseNode
      }}
      {if hideInPWI {
        <>
          {hasSession ? <ConvoUi.Divider /> : ReactElements.falseNode}
          {copyLinkItem}
          <ShareMenuItemsUi.LabelText
            style={NativeStyle.Object(dict{"maxWidth": JsValue.toUnknown(220.0)})}
          >
            {Lingui.trans(Lingui.msgTag`Note: This post is only visible to logged-in users.`)}
          </ShareMenuItemsUi.LabelText>
        </>
      } else {
        ReactElements.falseNode
      }}
      {if devModeEnabled {
        <>
          <ConvoUi.Divider />
          <ConvoUi.Item
            testID="postAtUriShareBtn"
            label={translate(Lingui.msgTag`Copy post at:// URI`)}
            onPress=onShareATURI
          >
            <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Copy post at:// URI`)}</ConvoUi.ItemText>
            <ShareMenuItemsUi.ItemIcon
              icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded" position=#right
            />
          </ConvoUi.Item>
          <ConvoUi.Item
            testID="postAuthorDIDShareBtn"
            label={translate(Lingui.msgTag`Copy author DID`)}
            onPress=onShareAuthorDID
          >
            <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Copy author DID`)}</ConvoUi.ItemText>
            <ShareMenuItemsUi.ItemIcon
              icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded" position=#right
            />
          </ConvoUi.Item>
        </>
      } else {
        ReactElements.falseNode
      }}
    </ConvoUi.Outer>
    {if canEmbed {
      <ShareMenuItemsUi.EmbedDialog
        control=embedPostControl postCid postUri record postAuthor timestamp
      />
    } else {
      ReactElements.falseNode
    }}
    {React.jsx(
      ShareViaChatDialog.\"SendViaChatDialog",
      {control: sendViaChatControl, onSelectChat: onSelectChatToShareTo},
    )}
  </>
})

let \"ShareMenuItems" = React.memo(\"ShareMenuItems")
let make = \"ShareMenuItems"
