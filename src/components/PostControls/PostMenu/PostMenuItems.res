module PostView = RescriptAtproto.PostView
module MenuItem = PostMenuUi.Item
module MenuIcon = ShareMenuItemsUi.ItemIcon
module MenuText = ConvoUi.ItemText
module Prompt = DraftUi.Prompt.Basic

type props = {
  testID: string,
  post: PostView.t,
  record: PostPresentationUi.postRecord,
  richText: SdkRichText.t,
  timestamp: string,
  threadgateRecord: Nullable.t<PostPresentationUi.threadgateRecord>,
  onShowLess: Nullable.t<FeedFeedbackQueue.interaction => unit>,
  logContext: BookmarkButton.logContext,
  forceGoogleTranslate: bool,
  includeControls: Nullable.t<bool>,
}

let renderWhen = (condition, render) => condition ? render() : ReactElements.falseNode

let \"PostMenuItems" = React.component(@directive("'use no memo'") (props: props) => {
  let post = props.post
  let record = props.record
  let richText = props.richText
  let threadgateRecord = props.threadgateRecord
  let onShowLess = props.onShowLess
  let logContext = props.logContext
  let forceGoogleTranslate = props.forceGoogleTranslate
  let includeControls = props.includeControls
  let session = PostMenuUi.useSession()
  let hasSession = PostMenuUi.hasSession(session)
  let currentAccount = PostMenuUi.currentAccount(session)
  let {translate: l} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let langPrefs = PostMenuUi.useLanguagePrefs()
  let deletePostMutate = PostMenuUi.useDelete().mutateAsync
  let pinMutation = PostMenuUi.usePin()
  let pinPostMutate = PostMenuUi.mutateAsync(pinMutation)
  let isPinPending = PostMenuUi.isPending(pinMutation)
  let requireSignIn = SessionAuth.useRequireAuth()
  let hiddenPosts = PostMenuUi.useHiddenPosts()
  let hidePost = PostMenuUi.useHiddenPostsApi().hidePost
  let feedFeedback = FeedFeedback.useFeedFeedbackContext()
  let feedItem = FeedFeedback.useFeedItemFeedback()
  let openLink = PostMenuUi.useOpenLink()
  let translation = Translation.useTranslate({
    key: PostView.uri(post),
    forceGoogleTranslate: Nullable.make(forceGoogleTranslate),
  })
  let clearTranslation = TranslationContext.clearTranslation(translation)
  let translate = TranslationContext.translate(translation)
  let translationState = TranslationContext.translationState(translation)
  let navigation = ReactNavigation.useNavigation()
  let mutedWordsDialogControl = PostMenuUi.useGlobalDialogs().mutedWordsDialogControl
  let blockPromptControl = BadgeUi.useDialogControl()
  let reportDialogControl = PostMenuUi.useReportDialogControl()
  let deletePromptControl = BadgeUi.useDialogControl()
  let hidePromptControl = BadgeUi.useDialogControl()
  let postInteractionSettingsDialogControl = BadgeUi.useDialogControl()
  let quotePostDetachConfirmControl = BadgeUi.useDialogControl()
  let hideReplyConfirmControl = BadgeUi.useDialogControl()
  let toggleReplyVisibility = Threadgate.useToggleReplyVisibilityMutation().mutateAsync
  let postUri = PostView.uri(post)
  let postCid = PostView.cid(post)
  let postAuthor = ProfileShadow.useProfileShadow(PostModeration.author(post))
  let quoteEmbed = React.useMemo2(() => {
    if !JsValue.isTruthy(currentAccount) || !JsValue.isTruthy(PostView.embed(post)) {
      Nullable.undefined
    } else {
      PostgateEmbeds.getMaybeDetachedQuoteEmbed({
        viewerDid: Nullable.getUnsafe(currentAccount).did,
        post,
      })
    }
  }, (post, currentAccount))
  let root = switch record.reply {
  | Nullable.Value(reply) =>
    switch reply.root {
    | Nullable.Value(root) => Nullable.make(root.uri)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  let rootUri = JsValue.isTruthy(root) ? Nullable.getUnsafe(root) : postUri
  let isReply = JsValue.isTruthy(record.reply)
  let threadMute = JsArray.babelTriple(PostMenuUi.useThreadMute(post, rootUri))
  let isThreadMuted = JsArray.tripleFirst(threadMute)
  let muteThread = JsArray.tripleSecond(threadMute)
  let unmuteThread = JsArray.tripleThird(threadMute)
  let isPostHidden = switch hiddenPosts {
  | Nullable.Value(value) if JsValue.isTruthy(value) => Array.includes(value, postUri)
  | _ => false
  }
  let accountDid = () =>
    switch currentAccount {
    | Nullable.Value(account) => Some(account.did)
    | _ => None
    }
  let isAuthor = Some(ProfileModeration.did(postAuthor)) === accountDid()
  let editPostState = UseEditPostState.useEditPostState(post)
  let editPostLabel = EditPostMenuItem.useEditPostMenuItemLabel(editPostState)
  let openComposer = PostMenuUi.useOpenComposer().openComposer
  let isRootPostAuthor =
    Some(RescriptAtproto.AtUri.make(rootUri)->RescriptAtproto.AtUri.host) === accountDid()
  let threadgateHiddenReplies = ThreadgateHiddenReplies.useMergedThreadgateHiddenReplies({
    threadgateRecord: threadgateRecord,
  })
  let isReplyHiddenByThreadgate = Set.has(threadgateHiddenReplies, postUri)
  let isPinned = PostActionUtils.viewerValue(post, PostMenuUi.pinned)->JsValue.isTruthy
  let quoteMutation = Postgate.useToggleQuoteDetachmentMutation()
  let toggleQuoteDetachment = ReactQuery.variableMutateAsyncObserved(quoteMutation)
  let isDetachPending = ReactQuery.variablePendingObserved(quoteMutation)
  let queueBlock =
    PostMenuUi.useBlock(postAuthor)->JsArray.BabelHead.fromPair->JsArray.BabelHead.read
  let mute = JsArray.babelPair(PostMenuUi.useMute(postAuthor))
  let queueMute = JsArray.pairFirst(mute)
  let queueUnmute = JsArray.pairSecond(mute)
  let prefetchPostInteractionSettings = PostInteractionPrefetch.usePrefetchPostInteractionSettings({
    postUri: PostView.uri(post),
    rootPostUri: rootUri,
  })
  let href = React.useMemo2(
    () =>
      ComposerEmbedUi.makePostLink(
        postAuthor,
        #post,
        RescriptAtproto.AtUri.make(postUri)->RescriptAtproto.AtUri.rkey,
      ),
    (postUri, postAuthor),
  )
  let metricContext: PostMenuActions.metricContext = {
    analytics,
    postUri,
    postAuthor,
    logContext,
    feedFeedback,
  }
  let onDeletePost = PostMenuActions.makeDelete(
    l,
    deletePostMutate,
    postUri,
    navigation,
    currentAccount,
    isAuthor,
    postAuthor,
    href,
  )
  let onToggleThreadMute = PostMenuActions.makeThreadMute(
    metricContext,
    l,
    isThreadMuted,
    muteThread,
    unmuteThread,
  )
  let metric = event => PostMenuActions.postMetric(metricContext, event)
  let onToggleWordsAndTagsMute = () => {
    metric("postMenu:openMuteWordsDialog")
    BadgeUi.openDialog(mutedWordsDialogControl)
  }
  let onCopyPostText = () => {
    ExpoClipboard.setStringAsync(RichTextHelpers.richTextToString(richText, true))->ignore
    RescriptUi.Toast.showRaw(
      JsValue.toUnknown(l(Lingui.msgTag`Copied to clipboard`)),
      {kind: #success},
    )
  }
  let onPressTranslate = () =>
    translate(
      TranslationContext.basicParams(
        ~text=record.text,
        ~expectedTargetLanguage=langPrefs.primaryLanguage,
        ~possibleSourceLanguages=PostMenuUi.getPostLanguageTags(post),
      ),
    )->ignore
  let onHidePost = () => {
    hidePost({uri: postUri})->ignore
    PostMenuUi.sendUnspecced(feedItem, FeedFeedback.Hide({}))->ignore
    PostUi.metric(analytics, "thread:click:hideReplyForMe", dict{})
  }
  let hideInPWI = switch ProfileModeration.labels(postAuthor) {
  | Nullable.Value(labels) =>
    JsArray.findRaw(labels, label => label.value == "!no-unauthenticated")->JsValue.isTruthy
  | _ => false
  }
  let feedbackToast = () =>
    RescriptUi.Toast.showDefault(
      React.string(l(Lingui.msg({message: "Feedback sent to feed operator", context: "toast"}))),
    )
  let onPressShowMore = () => {
    PostActionUtils.sendRaw(feedItem, Nullable.make("app.bsky.feed.defs#requestMore"))->ignore
    metric("post:showMore")
    feedbackToast()
  }
  let onPressShowLess = () => {
    PostActionUtils.sendRaw(feedItem, Nullable.make("app.bsky.feed.defs#requestLess"))->ignore
    metric("post:showLess")
    if JsValue.isTruthy(onShowLess) {
      let feedContext = switch feedItem.item {
      | Nullable.Value(item) => PostMenuUi.feedContext(item)
      | _ => Nullable.undefined
      }
      Nullable.getUnsafe(onShowLess)(PostMenuUi.feedbackInteraction(~item=postUri, ~feedContext))
    } else {
      feedbackToast()
    }
  }
  let onToggleQuotePostAttachment = PostMenuActions.makeQuoteToggle(
    l,
    post,
    quoteEmbed,
    toggleQuoteDetachment,
  )
  let canHidePostForMe = !isAuthor && !isPostHidden
  let canHideReplyForEveryone = !isAuthor && isRootPostAuthor && !isPostHidden && isReply
  let canDetachQuote =
    JsValue.isTruthy(quoteEmbed) && Nullable.getUnsafe(quoteEmbed).isOwnedByViewer
  let onToggleReplyVisibility = PostMenuActions.makeReplyToggle(
    l,
    analytics,
    rootUri,
    postUri,
    canHideReplyForEveryone,
    isReplyHiddenByThreadgate,
    toggleReplyVisibility,
  )
  let onPressPin = () => {
    PostUi.metric(analytics, isPinned ? "post:unpin" : "post:pin", dict{})
    pinPostMutate({postUri, postCid, action: isPinned ? #unpin : #pin})->ignore
  }
  let onBlockAuthor = PostMenuActions.makeBlock(metricContext, l, feedItem, queueBlock)
  let onMuteAuthor = PostMenuActions.makeMute(metricContext, l, feedItem, queueMute, queueUnmute)
  let onReportMisclassification = () =>
    openLink(
      `https://docs.google.com/forms/d/e/1FAIpQLSd0QPqhNFksDQf1YyOos7r1ofCLvmrKAH1lU042TaS3GAZaWQ/viewform?entry.1756031717=${UrlHelpers.toShareUrl(
          href,
        )}`,
    )->ignore
  let onLabelReply = () =>
    openLink(
      `https://docs.google.com/forms/d/e/1FAIpQLScWa03XbS_knVbSjnc4DENACN5A2YvBZjtjrpI1XdDbK7d3Ow/viewform?entry.1843100496=${UrlHelpers.toShareUrl(
          href,
        )}`,
    )->ignore
  let onSignIn = () => requireSignIn(() => ())
  let onPressHideTranslation = () => clearTranslation()
  let isDiscoverDebugUser =
    PostMenuUi.isInternal ||
    JsValue.isTruthy(
      JsObject.get(
        JsValue.toUnknown(PostMenuUi.discoverDebugDids),
        {
          let did = accountDid()
          JsValue.isTruthy(did) ? Option.getUnsafe(did) : ""
        },
      ),
    ) ||
    PostUi.enabled(PostUi.features(analytics), PostUi.debugFeedContext(PostUi.features(analytics)))
  let item = (~testID, ~label, ~onPress, ~icon, ~disabled=?, ()) =>
    switch disabled {
    | Some(disabled) =>
      <MenuItem testID label={l(label)} disabled onPress>
        <MenuText>{React.string(l(label))}</MenuText>
        <MenuIcon icon position=#right />
      </MenuItem>
    | None =>
      <MenuItem testID label={l(label)} onPress>
        <MenuText>{React.string(l(label))}</MenuText>
        <MenuIcon icon position=#right />
      </MenuItem>
    }
  let translateItem = () =>
    switch translationState {
    | TranslationContext.Loading(_) =>
      item(
        ~testID="postDropdownTranslateBtn",
        ~label=Lingui.msgTag`Translating…`,
        ~onPress=() => (),
        ~icon=SvgIconBubble.\"BubbleQuestion_Stroke2_Corner0_Rounded",
        (),
      )
    | Success(_) =>
      item(
        ~testID="postDropdownTranslateBtn",
        ~label=Lingui.msgTag`Hide translation`,
        ~onPress=onPressHideTranslation,
        ~icon=SvgIconBubble.\"BubbleQuestion_Stroke2_Corner0_Rounded",
        (),
      )
    | Idle(_) | Error(_) =>
      item(
        ~testID="postDropdownTranslateBtn",
        ~label=forceGoogleTranslate
          ? Lingui.msgTag`Open in Google Translate`
          : Lingui.msgTag`Translate`,
        ~onPress=onPressTranslate,
        ~icon=SvgIconBubble.\"BubbleQuestion_Stroke2_Corner0_Rounded",
        (),
      )
    }
  let accountIsMuted = () =>
    switch ProfileModeration.viewer(postAuthor) {
    | Nullable.Value(viewer) => JsValue.isTruthy(PostMenuUi.muted(viewer))
    | _ => false
    }
  let accountIsBlocked = () =>
    switch ProfileModeration.viewer(postAuthor) {
    | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.blocking(viewer))
    | _ => false
    }
  <>
    <ConvoUi.Outer>
      {if includeControls === Nullable.undefined {
        ReactElements.falseNode
      } else if JsValue.isTruthy(includeControls) {
        <PostMenuControlItems post logContext />
      } else {
        ReactElements.FalsyChild.make(JsValue.toUnknown(includeControls))
      }}
      {renderWhen(isAuthor, () => <>
        <ConvoUi.Group>
          {switch editPostState {
          | UseEditPostState.Unavailable(_) => ReactElements.falseNode
          | state =>
            let isAvailable = switch state {
            | Available(_) => true
            | _ => false
            }
            <MenuItem
              testID="postDropdownEditBtn"
              label=editPostLabel
              disabled={!isAvailable}
              onPress={() => {
                PostUi.metric(
                  analytics,
                  "post:edit:open",
                  dict{
                    "uri": JsValue.toUnknown(postUri),
                    "logContext": JsValue.toUnknown(logContext),
                    "timeRemainingMs": JsValue.toUnknown(
                      switch state {
                      | Available({timeRemaining}) => timeRemaining
                      | _ => 0.0
                      },
                    ),
                  },
                )
                openComposer({editPost: post})->ignore
              }}
            >
              <EditPostMenuItem state />
              <MenuIcon icon=EditPostMenuItem.\"EditPostIcon" position=#right />
            </MenuItem>
          }}
          {item(
            ~testID="pinPostBtn",
            ~label=isPinned
              ? Lingui.msgTag`Unpin from profile`
              : Lingui.msgTag`Pin to your profile`,
            ~disabled=isPinPending,
            ~onPress=onPressPin,
            ~icon=isPinPending ? PostMenuUi.loaderIcon : SvgIconPin.\"Pin_Stroke2_Corner0_Rounded",
            (),
          )}
        </ConvoUi.Group>
        <ConvoUi.Divider />
      </>)}
      <ConvoUi.Group>
        {if !hideInPWI || hasSession {
          <>
            {translateItem()}
            {item(
              ~testID="postDropdownCopyTextBtn",
              ~label=Lingui.msgTag`Copy post text`,
              ~onPress=onCopyPostText,
              ~icon=SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded",
              (),
            )}
          </>
        } else {
          item(
            ~testID="postDropdownSignInBtn",
            ~label=Lingui.msgTag`Sign in to view post`,
            ~onPress=onSignIn,
            ~icon=SvgIconEye.\"Eye_Stroke2_Corner0_Rounded",
            (),
          )
        }}
      </ConvoUi.Group>
      {if !hasSession || !feedFeedback.enabled {
        ReactElements.falseNode
      } else if !JsValue.isTruthy(feedItem.item) {
        ReactElements.FalsyChild.make(JsValue.toUnknown(feedItem.item))
      } else {
        <>
          <ConvoUi.Divider />
          <ConvoUi.Group>
            {item(
              ~testID="postDropdownShowMoreBtn",
              ~label=Lingui.msgTag`Show more like this`,
              ~onPress=onPressShowMore,
              ~icon=SvgIconEmoji.\"EmojiSmile_Stroke2_Corner0_Rounded",
              (),
            )}
            {item(
              ~testID="postDropdownShowLessBtn",
              ~label=Lingui.msgTag`Show less like this`,
              ~onPress=onPressShowLess,
              ~icon=SvgIconEmoji.\"EmojiSad_Stroke2_Corner0_Rounded",
              (),
            )}
          </ConvoUi.Group>
        </>
      }}
      {renderWhen(isDiscoverDebugUser, () => <>
        <ConvoUi.Divider />
        {item(
          ~testID="postDropdownReportMisclassificationBtn",
          ~label=Lingui.msgTag`Assign topic for algo`,
          ~onPress=onReportMisclassification,
          ~icon=SvgIconAtom.\"Atom_Stroke2_Corner0_Rounded",
          (),
        )}
        {renderWhen(
          isReply,
          () =>
            item(
              ~testID="postDropdownLabelReplyBtn",
              ~label=Lingui.msgTag`Label reply for algo`,
              ~onPress=onLabelReply,
              ~icon=SvgIconAtom.\"Atom_Stroke2_Corner0_Rounded",
              (),
            ),
        )}
      </>)}
      {renderWhen(hasSession, () => <>
        <ConvoUi.Divider />
        <ConvoUi.Group>
          {item(
            ~testID="postDropdownMuteThreadBtn",
            ~label=isThreadMuted ? Lingui.msgTag`Unmute thread` : Lingui.msgTag`Mute thread`,
            ~onPress=onToggleThreadMute,
            ~icon=isThreadMuted
              ? SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
              : SvgIconMute.\"Mute_Stroke2_Corner0_Rounded",
            (),
          )}
          {item(
            ~testID="postDropdownMuteWordsBtn",
            ~label=Lingui.msgTag`Mute words & tags`,
            ~onPress=onToggleWordsAndTagsMute,
            ~icon=SvgIconFilter.\"Filter_Stroke2_Corner0_Rounded",
            (),
          )}
        </ConvoUi.Group>
      </>)}
      {renderWhen(
        hasSession && (canHideReplyForEveryone || canDetachQuote || canHidePostForMe),
        () => <>
          <ConvoUi.Divider />
          <ConvoUi.Group>
            {renderWhen(
              canHidePostForMe,
              () =>
                item(
                  ~testID="postDropdownHideBtn",
                  ~label=isReply
                    ? Lingui.msgTag`Hide reply for me`
                    : Lingui.msgTag`Hide post for me`,
                  ~onPress=() => BadgeUi.openDialog(hidePromptControl),
                  ~icon=SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
                  (),
                ),
            )}
            {renderWhen(
              canHideReplyForEveryone,
              () => {
                let label = isReplyHiddenByThreadgate
                  ? Lingui.msgTag`Show reply for everyone`
                  : Lingui.msgTag`Hide reply for everyone`
                let icon = isReplyHiddenByThreadgate
                  ? SvgIconEye.\"Eye_Stroke2_Corner0_Rounded"
                  : SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded"
                if isReplyHiddenByThreadgate {
                  item(
                    ~testID="postDropdownHideBtn",
                    ~label,
                    ~onPress=onToggleReplyVisibility,
                    ~icon,
                    (),
                  )
                } else {
                  item(
                    ~testID="postDropdownHideBtn",
                    ~label,
                    ~onPress=() => BadgeUi.openDialog(hideReplyConfirmControl),
                    ~icon,
                    (),
                  )
                }
              },
            )}
            {if canDetachQuote {
              let quote = Nullable.getUnsafe(quoteEmbed)
              <MenuItem
                disabled=isDetachPending
                testID="postDropdownHideBtn"
                label={quote.isDetached
                  ? l(Lingui.msgTag`Re-attach quote`)
                  : l(Lingui.msgTag`Detach quote`)}
                onPress={quote.isDetached
                  ? PostMenuUi.rawAction(onToggleQuotePostAttachment)
                  : PostMenuUi.rawAction(() => BadgeUi.openDialog(quotePostDetachConfirmControl))}
              >
                <MenuText>
                  {React.string(
                    quote.isDetached
                      ? l(Lingui.msgTag`Re-attach quote`)
                      : l(Lingui.msgTag`Detach quote`),
                  )}
                </MenuText>
                <MenuIcon
                  icon={isDetachPending
                    ? PostMenuUi.loaderIcon
                    : quote.isDetached
                    ? SvgIconEye.\"Eye_Stroke2_Corner0_Rounded"
                    : SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded"}
                  position=#right
                />
              </MenuItem>
            } else if !JsValue.isTruthy(quoteEmbed) {
              ReactElements.FalsyChild.make(JsValue.toUnknown(quoteEmbed))
            } else {
              ReactElements.falseNode
            }}
          </ConvoUi.Group>
        </>,
      )}
      {renderWhen(hasSession, () => <>
        <ConvoUi.Divider />
        <ConvoUi.Group>
          {renderWhen(
            !isAuthor,
            () => <>
              <MenuItem
                testID="postDropdownMuteBtn"
                label={accountIsMuted()
                  ? l(Lingui.msgTag`Unmute account`)
                  : l(Lingui.msgTag`Mute account`)}
                onPress={() => onMuteAuthor()->ignore}
              >
                <MenuText>
                  {React.string(
                    accountIsMuted()
                      ? l(Lingui.msgTag`Unmute account`)
                      : l(Lingui.msgTag`Mute account`),
                  )}
                </MenuText>
                <MenuIcon
                  icon={accountIsMuted()
                    ? SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
                    : SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"}
                  position=#right
                />
              </MenuItem>
              {renderWhen(
                !accountIsBlocked(),
                () =>
                  item(
                    ~testID="postDropdownBlockBtn",
                    ~label=Lingui.msgTag`Block account`,
                    ~onPress=() => BadgeUi.openDialog(blockPromptControl),
                    ~icon=SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded",
                    (),
                  ),
              )}
              {item(
                ~testID="postDropdownReportBtn",
                ~label=Lingui.msgTag`Report post`,
                ~onPress=() => PostMenuUi.openReport(reportDialogControl),
                ~icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
                (),
              )}
            </>,
          )}
          {renderWhen(
            isAuthor,
            () => <>
              {
                let start = PostMenuUi.prefetchStart(
                  ~testID="postDropdownEditPostInteractions",
                  ~label=l(Lingui.msgTag`Edit interaction settings`),
                  ~onPress=() => BadgeUi.openDialog(postInteractionSettingsDialogControl),
                )
                let prefetchProps = PostMenuUi.isWeb
                  ? PostMenuUi.hoverPrefetch(~onHoverIn=prefetchPostInteractionSettings)
                  : PostMenuUi.pressPrefetch(~onPressIn=prefetchPostInteractionSettings)
                React.jsxs(
                  MenuItem.make,
                  JsObject.assignTwo(
                    start,
                    prefetchProps,
                    {
                      PostMenuUi.children: React.array([
                        <MenuText>
                          {React.string(l(Lingui.msgTag`Edit interaction settings`))}
                        </MenuText>,
                        <MenuIcon
                          icon=SvgIconSettingsGear2.\"SettingsGear2_Stroke2_Corner0_Rounded"
                          position=#right
                        />,
                      ]),
                    },
                  ),
                )
              }
              {item(
                ~testID="postDropdownDeleteBtn",
                ~label=Lingui.msgTag`Delete post`,
                ~onPress=() => BadgeUi.openDialog(deletePromptControl),
                ~icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded",
                (),
              )}
            </>,
          )}
        </ConvoUi.Group>
      </>)}
    </ConvoUi.Outer>
    <Prompt
      control=deletePromptControl
      title={l(Lingui.msgTag`Delete this post?`)}
      description={l(Lingui.msgTag`If you remove this post, you won't be able to recover it.`)}
      onConfirm=onDeletePost
      confirmButtonCta={l(Lingui.msgTag`Delete`)}
      confirmButtonColor=#negative
    />
    <Prompt
      control=hidePromptControl
      title={isReply ? l(Lingui.msgTag`Hide this reply?`) : l(Lingui.msgTag`Hide this post?`)}
      description={l(
        Lingui.msgTag`This post will be hidden from feeds and threads. This cannot be undone.`,
      )}
      onConfirm=onHidePost
      confirmButtonCta={l(Lingui.msgTag`Hide`)}
    />
    <PostMenuUi.ReportDialog
      control=reportDialogControl
      showSuccessToast=true
      subject={JsObject.copyWithOverrides(post, {"$type": "app.bsky.feed.defs#postView"})}
      onAfterSubmit={({reason}) => {
        PostMenuUi.sendUnspecced(feedItem, FeedFeedback.Report({reason: reason}))->ignore
        metric("postMenu:reportPost")
      }}
    />
    <PostMenuUi.InteractionSettingsDialog
      control=postInteractionSettingsDialogControl
      postUri={PostView.uri(post)}
      rootPostUri=rootUri
      initialThreadgateView={PostPresentationUi.threadgate(post)}
    />
    <Prompt
      control=quotePostDetachConfirmControl
      title={l(Lingui.msgTag`Detach quote post?`)}
      description={l(
        Lingui.msgTag`This will remove your post from this quote post for all users, and replace it with a placeholder.`,
      )}
      onConfirm={() => onToggleQuotePostAttachment()->ignore}
      confirmButtonCta={l(Lingui.msgTag`Yes, detach`)}
    />
    <Prompt
      control=hideReplyConfirmControl
      title={l(Lingui.msgTag`Hide this reply?`)}
      description={l(
        Lingui.msgTag`This reply will be sorted into a hidden section at the bottom of your thread and will mute notifications for subsequent replies - both for yourself and others.`,
      )}
      onConfirm={() => onToggleReplyVisibility()->ignore}
      confirmButtonCta={l(Lingui.msgTag`Yes, hide`)}
    />
    <PostMenuUi.BlockDialog control=blockPromptControl profile=postAuthor onBlock=onBlockAuthor />
  </>
})

let \"PostMenuItems" = React.memo(\"PostMenuItems")
let make = \"PostMenuItems"
