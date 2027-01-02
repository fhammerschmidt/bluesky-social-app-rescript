module Item = MessageItemUi
module Parts = MessageItemParts
module Lex = LexiconBindings
module Profile = ProfileModeration
module Animated = Reanimated
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
let avatarSize = 28.0
let clusteredMessageGap = 2.0
let borderRadius = 20.0
let squaredBorderRadius = 4.0
let displayNameInset = 20.0

type props = {
  item: Item.messageItem,
  isGroupChat?: bool,
  prevMessage: Null.t<unknown>,
  nextMessage: Null.t<unknown>,
  relatedProfiles: Util.relatedProfiles,
}

let messageIsReply = message =>
  switch Lex.asType(DmLexicon.messageView, message) {
  | Nullable.Value(message) =>
    Lex.isType(DmLexicon.messageView, message->Item.replyTo) ||
    Lex.isType(Item.deletedMessage, message->Item.replyTo) ||
    Lex.isType(Item.beforeJoined, message->Item.replyTo)
  | _ => false
  }

let dateMillis = sentAt => sentAt->Date.fromString->Date.getTime

let isWithinClusterBoundary = (
  message: DmLexicon.message,
  adjacentMessage,
  isFromSameSender,
  direction,
) => {
  if (
    messageIsReply(
      direction === #prev ? JsValue.toUnknown(message) : JsValue.toUnknown(adjacentMessage),
    )
  ) {
    true
  } else if !isFromSameSender {
    true
  } else {
    switch Lex.asType(DmLexicon.messageView, adjacentMessage) {
    | Nullable.Value(adjacentMessage) =>
      let diff =
        direction === #next
          ? dateMillis(adjacentMessage.sentAt) -. dateMillis(message.sentAt)
          : dateMillis(message.sentAt) -. dateMillis(adjacentMessage.sentAt)
      diff > Util.\"CLUSTERED_MESSAGE_THRESHOLD_MS"->Int.toFloat
    | _ => true
    }
  }
}

let \"MessageItem" = (props: props) => {
  let t = Ui.useTheme()
  let {currentAccount} = DmEmojiUi.useSession()
  let l = Lingui.useLingui().translate
  let moderationOpts = ConvoHeaderUi.useModerationOpts()
  let queryClient = ReactQuery.useQueryClient()
  let item = props.item
  let (message, isPending) = switch item {
  | Message({message}) => (Item.asDmMessage(message), false)
  | PendingMessage({message}) => (Item.asDmMessage(message), true)
  }
  let relatedProfiles = props.relatedProfiles
  let isGroupChat = props.isGroupChat->Option.getOr(false)
  let profile = Item.useMaybeProfileShadow(
    relatedProfiles->Map.get((message->Item.requiredSender).did),
  )
  let {openReactions} = MessageOverlays.useMessageDialogs()
  let {scrollToMessage, highlightedMessage} = MessageReplies.useMessageReplies()
  let replyTo = Item.narrowReply(message->Item.replyTo)
  let replyToMessageId = switch replyTo {
  | Some(Item.Message(message)) => Some(message->DmMessageActionUi.messageId)
  | Some(Item.Deleted(message)) => Some(message.id)
  | _ => None
  }
  let onPressReplyTo = switch replyToMessageId {
  | Some(id) if id !== "" => Some(() => scrollToMessage(id))
  | _ => None
  }
  let displayName = switch profile {
  | Some(profile) => Null.make(Parts.displayName(profile))
  | None => Null.null
  }
  let currentDid = DmMessageActionUi.accountDid(currentAccount)
  let messageDid = GetMessageInfo.senderDid(message.sender)
  let isFromSelf = messageDid->Option.isSome && messageDid === currentDid
  let prevMessage = props.prevMessage
  let nextMessage = props.nextMessage
  let prev = Lex.asType(DmLexicon.messageView, prevMessage)
  let next = Lex.asType(DmLexicon.messageView, nextMessage)
  let isPrevFromSameSender = switch prev {
  | Nullable.Value(prev) =>
    messageDid->Option.isSome && GetMessageInfo.senderDid(prev.sender) === messageDid
  | _ => false
  }
  let isNextFromSameSender = switch next {
  | Nullable.Value(next) =>
    messageDid->Option.isSome && GetMessageInfo.senderDid(next.sender) === messageDid
  | _ => false
  }
  let isFirstInCluster = isWithinClusterBoundary(message, prevMessage, isPrevFromSameSender, #prev)
  let isLastInCluster = isWithinClusterBoundary(message, nextMessage, isNextFromSameSender, #next)
  let hasLargeGapFromPrev = switch prev {
  | Nullable.Value(prev) =>
    dateMillis(message.sentAt) -. dateMillis(prev.sentAt) >
      Util.\"MESSAGE_GAP_THRESHOLD_MS"->Int.toFloat
  | _ => true
  }
  let isInCluster = !(isFirstInCluster && isLastInCluster)
  let isInMiddleOfCluster = isInCluster && !isFirstInCluster && !isLastInCluster
  let visibleReactions = React.useMemo2(
    () => Util.filterBlockedReactions(message.reactions, relatedProfiles),
    (message.reactions, relatedProfiles),
  )
  let hasReactions = visibleReactions->Array.length > 0
  let prevHasReactions = switch prev {
  | Nullable.Value(prev) =>
    Util.filterBlockedReactions(prev.reactions, relatedProfiles)->Array.length > 0
  | _ => false
  }
  let isNextEmojiOnly = switch next {
  | Nullable.Value(next) => Item.isOnlyEmoji(next.text)
  | _ => false
  }
  let isPrevEmojiOnly = switch prev {
  | Nullable.Value(prev) => Item.isOnlyEmoji(prev.text)
  | _ => false
  }
  let squaredBottomCorner =
    !hasReactions && !isNextEmojiOnly && isInCluster && (isInMiddleOfCluster || isFirstInCluster)
  let squaredTopCorner =
    !prevHasReactions && !isPrevEmojiOnly && isInCluster && (isInMiddleOfCluster || isLastInCluster)
  let pendingColor = t.palette.primary_300
  let bubbleColor = isFromSelf
    ? (isPending ? pendingColor : t.palette.primary_500)
    : t.palette.contrast_50
  let highlightColor = isFromSelf ? t.palette.primary_300 : t.palette.primary_100
  let rt = SdkRichText.make({text: message.text, facets: message->Item.facets})
  let isEmojiOnly = Item.isOnlyEmoji(message.text)
  let recordEmbed = Lex.asType(DmLexicon.recordEmbed, message.embed)
  let inviteEmbed = Lex.asType(DmLexicon.joinLink, message.embed)
  let hasEmbed =
    recordEmbed->Nullable.toOption->Option.isSome || inviteEmbed->Nullable.toOption->Option.isSome
  let hasEmbedAndText = hasEmbed && SdkRichText.text(rt)->String.length > 0
  let targetBottomRadius = squaredBottomCorner ? squaredBorderRadius : borderRadius
  let targetTopRadius = squaredTopCorner || hasEmbedAndText ? squaredBorderRadius : borderRadius
  let bottomRadiusSV = Animated.useSharedValue(targetBottomRadius)
  let topRadiusSV = Animated.useSharedValue(targetTopRadius)
  let showDisplayName = isGroupChat && !isFromSelf && isFirstInCluster && !isEmojiOnly
  let showAvatar = isGroupChat && !isFromSelf && isLastInCluster
  let withTiming = Animated.withTimingValue
  // Emoji-only bubbles have no background; direct radius updates avoid Android re-layout dropping the final glyph.
  React.useEffect3(() => {
    bottomRadiusSV->Animated.set(
      isEmojiOnly ? targetBottomRadius : withTiming(targetBottomRadius, {duration: 300.0}),
    )
    None
  }, (targetBottomRadius, bottomRadiusSV, isEmojiOnly))
  React.useEffect3(() => {
    topRadiusSV->Animated.set(
      isEmojiOnly ? targetTopRadius : withTiming(targetTopRadius, {duration: 300.0}),
    )
    None
  }, (targetTopRadius, topRadiusSV, isEmojiOnly))
  let highlightSV = Animated.useSharedValue(0.0)
  let highlightKey = switch highlightedMessage {
  | Null.Value(highlighted) if highlighted.id === message->DmMessageActionUi.messageId =>
    Null.make(highlighted.key)
  | _ => Null.null
  }
  let withSequence = Animated.withSequenceValue
  React.useEffect2(() => {
    if highlightKey !== Null.null {
      highlightSV->Animated.set(
        withSequence(
          withTiming(1.0, {duration: 150.0}),
          Animated.withDelay(400.0, withTiming(0.0, {duration: 450.0})),
        ),
      )
    }
    None
  }, (highlightKey, highlightSV))
  let interpolateColor = Animated.interpolateColorValue
  let highlightStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown(
        interpolateColor(highlightSV->Animated.get, [0.0, 1.0], [bubbleColor, highlightColor]),
      ),
    },
  ))
  let borderRadiusStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    isFromSelf
      ? dict{
          "borderBottomRightRadius": JsValue.toUnknown(bottomRadiusSV->Animated.get),
          "borderTopRightRadius": JsValue.toUnknown(topRadiusSV->Animated.get),
        }
      : dict{
          "borderBottomLeftRadius": JsValue.toUnknown(bottomRadiusSV->Animated.get),
          "borderTopLeftRadius": JsValue.toUnknown(topRadiusSV->Animated.get),
        },
  ))
  let avatar = switch (profile, moderationOpts) {
  | (Some(profile), Nullable.Value(moderationOpts)) =>
    let kind = switch profile->Item.associated {
    | Nullable.Value(associated) if associated.labeler => #labeler
    | _ => #user
    }
    <Item.Avatar
      profile
      size=avatarSize
      kind
      onBeforePress={() => UnstableProfileCache.unstableCacheProfileView(queryClient, profile)}
      moderation={Profile.moderate(profile, moderationOpts)->Profile.ui("avatar")}
    />
  | _ => <Item.AvatarPlaceholder size=avatarSize />
  }
  let groupedReactions = React.useMemo1(
    () => ReactionsDialog.groupReactions(Nullable.make(visibleReactions)),
    [visibleReactions],
  )
  let reactions = visibleReactions
  let hasSelfReacted = reactions->Array.some(r => Some(r.sender.did) === currentDid)
  let reactionsLabel = React.useMemo5(() => {
    if reactions->Array.length == 0 {
      ""
    } else if reactions->Array.length == 1 {
      let reaction = reactions->Array.getUnsafe(0)
      let sender = reaction.sender
      if Some(sender.did) === currentDid {
        l(Lingui.msgTag`You reacted ${Lingui.Text(reaction.value)}`)
      } else {
        let memberSender = relatedProfiles->Map.get(sender.did)
        switch memberSender {
        | Some(memberSender) =>
          l(
            Lingui.msgTag`${Lingui.Text(Parts.displayName(memberSender))} reacted ${Lingui.Text(
              reaction.value,
            )}`,
          )
        | _ => l(Lingui.msgTag`Someone reacted ${Lingui.Text(reaction.value)}`)
        }
      }
    } else {
      l(
        Lingui.msgTag`${Lingui.Text(
          Item.pluralCount(
            reactions->Array.length->Int.toFloat,
            {one: "# person", other: "# people"},
          ),
        )} reacted – ${Lingui.Text(groupedReactions->Array.map(g => g.value)->Array.join(" "))}`,
      )
    }
  }, (reactions, groupedReactions, currentDid, relatedProfiles, l))
  let appliedReactions =
    <Item.LayoutConfig skipEntering=true skipExiting=true>
      {hasReactions
        ? <Item.AnimatedView
            entering=Animated.fadeIn
            exiting=Animated.fadeOut
            style={Style.Array([
              Ui.absolute,
              Item.stringStyle("top", "100%"),
              Style.Array(
                isFromSelf
                  ? [DmEmojiUi.right0]
                  : [DmEmojiUi.left0, isGroupChat ? Ui.mlSm : Style.False],
              ),
              Ui.pxSm,
              Ui.z10,
            ])}
          >
            <Item.ReactionPressable
              accessible=true
              accessibilityLabel=reactionsLabel
              accessibilityHint={isGroupChat
                ? Some(l(Lingui.msg({message: "Tap to view reactions"})))
                : None}
              style={Style.Array([
                Ui.flexRow,
                Ui.gap2xs,
                isFromSelf ? Ui.justifyEnd : Ui.justifyStart,
                Item.roundedLg,
                Ui.border,
                Style.Object(t.atoms.border_contrast_low),
                Style.Object(t.atoms->Item.shadowXs),
                Ui.pxSm,
                hasSelfReacted
                  ? Item.stringStyle("backgroundColor", t.palette.primary_100)
                  : Style.Object(t.atoms.bg_contrast_25),
                Style.Object(
                  dict{
                    "paddingTop": JsValue.toUnknown(
                      Item.platformNumber({android: 2.0, default_: 3.0}),
                    ),
                    "paddingBottom": JsValue.toUnknown(
                      Item.platformNumber({android: 2.0, default_: 3.0}),
                    ),
                    "transform": JsValue.toUnknown([dict{"translateY": JsValue.toUnknown(-6.0)}]),
                  },
                ),
              ])}
              onPress={isGroupChat ? Some(() => openReactions(message)) : None}
            >
              {groupedReactions
              ->Array.slice(~start=0, ~end=10)
              ->Array.map(group =>
                React.jsxKeyed(
                  Item.AnimatedView.make,
                  {
                    entering: ?Item.nativeAnimation(
                      Animated.zoomIn->Animated.springify(200.0)->Animated.delay(400.0),
                    ),
                    exiting: ?(
                      groupedReactions->Array.length > 1
                        ? Item.nativeAnimation(Animated.zoomOut->Animated.delay(200.0))
                        : None
                    ),
                    layout: ?Item.nativeAnimation(Animated.linearTransition->Animated.delay(300.0)),
                    style: Style.Array([Item.py2xs]),
                    children: <Ui.Text
                      emoji=true
                      style={Style.Array([
                        Ui.textMd,
                        Style.Object(
                          dict{
                            "textAlignVertical": JsValue.toUnknown("center"),
                            "includeFontPadding": JsValue.toUnknown(false),
                          },
                        ),
                      ])}
                    >
                      {React.string(group.value)}
                    </Ui.Text>,
                  },
                  ~key=group.value,
                  (),
                )
              )
              ->React.array}
              {(groupedReactions->Array.length !== reactions->Array.length ||
                groupedReactions->Array.length > 10) && reactions->Array.length > 1
                ? <View style={Style.Array([Item.p2xs, Item.pl0, Ui.justifyCenter])}>
                    <Ui.Text
                      style={Style.Array([
                        Ui.textSm,
                        Ui.fontMedium,
                        hasSelfReacted
                          ? Item.stringStyle("color", t.palette->Item.primary900)
                          : Style.Object(t.atoms.text_contrast_high),
                        Style.Object(
                          dict{
                            "textAlignVertical": JsValue.toUnknown("center"),
                            "includeFontPadding": JsValue.toUnknown(false),
                          },
                        ),
                      ])}
                    >
                      {React.int(reactions->Array.length)}
                    </Ui.Text>
                  </View>
                : React.null}
            </Item.ReactionPressable>
          </Item.AnimatedView>
        : React.null}
    </Item.LayoutConfig>
  let messageInset = Item.platformInsets({android: Item.mxSm, ios: Item.mxMd, web: Item.mxLg})
  <>
    {hasLargeGapFromPrev
      ? React.jsx(DateDivider.\"DateDivider", {date: message.sentAt})
      : React.null}
    <View
      style={Style.Array([
        messageInset,
        isFirstInCluster ? Item.mtMd : Item.numberStyle("marginTop", clusteredMessageGap),
        hasReactions ? Item.numberStyle("paddingBottom", 26.0) : Style.False,
      ])}
    >
      <View style={Style.Array([Ui.relative])}>
        {showAvatar
          ? <View style={Style.Array([Ui.absolute, Item.bottom0, Item.z50])}>{avatar}</View>
          : React.null}
        <View
          style={Style.Array([
            Ui.relative,
            Item.flexGrow,
            !isFromSelf && isGroupChat ? Item.numberStyle("paddingLeft", avatarSize) : Style.False,
          ])}
        >
          {switch replyTo {
          | Some(replyTo) =>
            React.jsx(
              Parts.\"ReplyCaption",
              {
                replyTo,
                isFromSelf,
                isGroupChat,
                replierDisplayName: displayName,
                relatedProfiles,
                onPress: onPressReplyTo,
              },
            )
          | None =>
            switch displayName {
            | Null.Value(displayName) if displayName !== "" && showDisplayName =>
              <Ui.Text
                style={Style.Array([
                  Ui.textXs,
                  Style.Object(t.atoms.text_contrast_medium),
                  Item.ptXs,
                  Item.pb2xs,
                  Item.numberStyle("paddingLeft", displayNameInset),
                ])}
                emoji=true
              >
                {React.string(displayName)}
              </Ui.Text>
            | _ => React.null
            }
          }}
          {switch profile {
          | Some(profile) if BlockedAndMuted.isBlockedOrBlocking(profile) && isGroupChat =>
            React.jsx(Parts.\"BlockedPlaceholder", {profile, style: borderRadiusStyle})
          | _ =>
            <View style={Style.Array([Ui.relative])}>
              {React.jsxs(
                ActionsWrapper.\"ActionsWrapper",
                {
                  isFromSelf,
                  message,
                  senderProfile: profile,
                  moderationOpts,
                  children: React.array([
                    switch recordEmbed {
                    | Nullable.Value(embed) =>
                      React.jsx(
                        MessageItemEmbed.\"MessageItemEmbed",
                        {
                          embed,
                          isFromSelf,
                          isGroupChat,
                          squaredBottomCorner: squaredBottomCorner || hasEmbedAndText,
                          squaredTopCorner,
                          highlightSV,
                        },
                      )
                    | _ => React.null
                    },
                    switch inviteEmbed {
                    | Nullable.Value(embed) =>
                      React.jsx(
                        MessageItemInviteEmbed.\"MessageItemInviteEmbed",
                        {
                          embed,
                          isFromSelf,
                          isGroupChat,
                          squaredBottomCorner: squaredBottomCorner || hasEmbedAndText,
                          squaredTopCorner,
                          highlightSV,
                        },
                      )
                    | _ => React.null
                    },
                    SdkRichText.text(rt)->String.length > 0
                      ? <Item.AnimatedView
                          accessibilityHint={l(
                            Lingui.msg({
                              message: "Double tap or long press the message to add a reaction",
                            }),
                          )}
                          style={Style.Array([
                            !isFromSelf && isGroupChat ? Ui.mlSm : Style.False,
                            !isEmojiOnly
                              ? Style.Array([
                                  Ui.roundedXl,
                                  Ui.pySm,
                                  Ui.pxMd,
                                  Ui.maxWFull,
                                  Item.numberStyle(
                                    "marginTop",
                                    hasEmbedAndText ? clusteredMessageGap : 0.0,
                                  ),
                                  isFromSelf ? Ui.selfEnd : Ui.selfStart,
                                  borderRadiusStyle,
                                  highlightStyle,
                                ])
                              : Style.False,
                          ])}
                        >
                          {switch replyTo {
                          | Some(replyTo) if !isEmojiOnly =>
                            React.jsx(
                              Parts.\"ReplyQuote",
                              {replyTo, isFromSelf, relatedProfiles, onPress: onPressReplyTo},
                            )
                          | _ => React.null
                          }}
                          <Item.RichTextView
                            value=rt
                            style={Style.Array([
                              Ui.textMd,
                              isFromSelf
                                ? Item.stringStyle("color", t.palette->Item.white)
                                : Style.False,
                              isEmojiOnly
                                ? Style.Array([
                                    Ui.leadingTight,
                                    !isFromSelf
                                      ? Item.platformStyle({
                                          android: Item.numberStyle("marginTop", Item.mt2xsValue),
                                          default_: Item.numberStyle(
                                            "marginBottom",
                                            -.Item.mbSmValue,
                                          ),
                                        })
                                      : Style.False,
                                  ])
                                : Style.False,
                            ])}
                            interactiveStyle=Ui.underline
                            enableTags=true
                            emojiMultiplier=3.0
                            shouldProxyLinks=true
                          />
                        </Item.AnimatedView>
                      : React.null,
                  ]),
                },
              )}
              {appliedReactions}
            </View>
          }}
        </View>
      </View>
      {isLastInCluster
        ? React.jsx(
            Parts.\"MessageItemMetadata",
            {item, style: Style.Array([isFromSelf ? Item.textRight : Item.textLeft])},
          )
        : React.null}
    </View>
  </>
}

let \"MessageItem" = React.memo(React.component(\"MessageItem"))
let \"MessageItemMetadata" = Parts.\"MessageItemMetadata"

let make = \"MessageItem"
