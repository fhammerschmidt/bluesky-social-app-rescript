module Item = MessageItemUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

let displayName = profile =>
  CreateSanitizedDisplayName.createSanitizedDisplayName(profile, None, Nullable.undefined)

let color = value => Item.stringStyle("color", value)

type metadataProps = {item: Item.messageItem, style: Style.t}

let \"MessageItemMetadata" = (props: metadataProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let item = props.item
  let handleRetry = event =>
    switch item.retry {
    | Some(_) if item.kind === #"pending-message" =>
      event->Item.preventDefault
      item->Item.retryMessage
      Some(false)
    | _ => None
    }
  let errorColor = t.palette->Item.negative400
  if item.kind === #"pending-message" && item.failed->Option.getOr(false) {
    <Ui.Text style={Style.Array([Ui.textXs, Item.my2xs, color(errorColor), props.style])}>
      <Ui.Text style={Style.Array([Ui.textXs, color(errorColor)])}>
        {Lingui.trans(Lingui.msg({message: "Message failed to send."}))}
      </Ui.Text>
      {item.retry->Option.isSome
        ? <>
            {React.string(" ")}
            <Item.RetryLink
              label={l(Lingui.msg({message: "Click to retry failed message"}))}
              to="#"
              onPress=handleRetry
              style={Style.Array([Ui.textXs, color(errorColor)])}
            >
              {Lingui.trans(Lingui.msg({message: "Tap to retry"}))}
            </Item.RetryLink>
            {React.string(".")}
          </>
        : React.null}
    </Ui.Text>
  } else {
    React.null
  }
}

let \"MessageItemMetadata" = React.memo(React.component(\"MessageItemMetadata"))

type blockedProps = {profile: Profile.view, style?: Style.t}

let \"BlockedPlaceholder" = (props: blockedProps) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let control = DmReactionUi.usePromptControl()
  let (_, queueUnblock) = ConvoUi.useBlockMutationQueue(props.profile)
  let blocking = props.profile->Item.isBlocking
  <>
    <Item.BlockedButton
      style={Style.Array([
        Item.stringStyle("maxWidth", Util.\"MESSAGE_BUBBLE_MAX_WIDTH"),
        Ui.selfStart,
      ])}
      label={blocking
        ? l(Lingui.msg({message: "This message is hidden because you are blocking this user."}))
        : l(Lingui.msg({message: "This message is hidden because this user is blocking you."}))}
      accessibilityHint={l(Lingui.msg({message: "Tap for details"}))}
      onPress={() => control->BadgeUi.openDialog}
    >
      <Item.AnimatedView
        style={Style.Array([
          Ui.mlSm,
          Ui.roundedXl,
          Ui.pySm,
          Ui.pxMd,
          Style.Object(t.atoms.bg),
          Ui.selfStart,
          Ui.border,
          Style.Object(t.atoms->Item.borderContrastHigh),
          Ui.flexShrink,
          props.style->Option.getOr(Style.Undefined),
        ])}
      >
        <Ui.Text
          style={Style.Array([
            Ui.textSm,
            Ui.leadingSnug,
            Item.italic,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {blocking
            ? Lingui.trans(
                Lingui.msg({message: "This message is hidden because you are blocking this user."}),
              )
            : Lingui.trans(
                Lingui.msg({message: "This message is hidden because this user is blocking you."}),
              )}
        </Ui.Text>
      </Item.AnimatedView>
    </Item.BlockedButton>
    <Item.PromptOuter control>
      <Item.PromptContent>
        <Item.PromptTitle>
          {blocking
            ? Lingui.trans(
                Lingui.msgTag`You are blocking ${Lingui.Text(
                  Handles.sanitizeHandle(PostUi.handle(props.profile), Some("@"), None),
                )}`,
              )
            : Lingui.trans(
                Lingui.msgTag`${Lingui.Text(
                  Handles.sanitizeHandle(PostUi.handle(props.profile), Some("@"), None),
                )} is blocking you`,
              )}
        </Item.PromptTitle>
        <Item.PromptDescription>
          {blocking
            ? Lingui.trans(
                Lingui.msg({
                  message: "Messages from this person are hidden while you are blocking them.",
                }),
              )
            : Lingui.trans(
                Lingui.msg({
                  message: "Messages from this person are hidden while they are blocking you.",
                }),
              )}
        </Item.PromptDescription>
        <Item.PromptActions>
          <Item.PromptAction
            onPress={() => ()} cta={l(Lingui.msg({message: "Okay"}))} color=#primary
          />
          {blocking && !(props.profile->Item.blockedByList)
            ? <Item.PromptAction
                onPress={() => queueUnblock()->ignore}
                cta={l(Lingui.msg({message: "Unblock"}))}
                color=#secondary
              />
            : React.null}
        </Item.PromptActions>
      </Item.PromptContent>
    </Item.PromptOuter>
  </>
}

let \"BlockedPlaceholder" = React.component(\"BlockedPlaceholder")

type captionProps = {
  replyTo: Item.reply,
  isFromSelf: bool,
  isGroupChat: bool,
  replierDisplayName: Null.t<string>,
  relatedProfiles: Util.relatedProfiles,
  onPress: option<unit => unit>,
}

let \"ReplyCaption" = (props: captionProps) => {
  let theme = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {currentAccount} = DmEmojiUi.useSession()
  let replierDisplayName = props.replierDisplayName
  let caption = switch props.replyTo {
  | Item.BeforeJoined => l(Lingui.msg({message: "Someone replied"}))
  | _ =>
    let senderDid = Item.senderDid(props.replyTo)
    let originalSenderIsSelf = senderDid === DmMessageActionUi.accountDid(currentAccount)
    let originalProfile = senderDid->Option.flatMap(did => props.relatedProfiles->Map.get(did))
    let originalName = if originalSenderIsSelf {
      Null.null
    } else {
      switch originalProfile {
      | Some(profile) if JsValue.isTruthy(profile) => Null.make(displayName(profile))
      | _ => Null.null
      }
    }
    switch (props.isFromSelf, originalSenderIsSelf) {
    | (true, true) => l(Lingui.msg({message: "You replied to yourself"}))
    | (true, false) if JsValue.isTruthy(originalName) =>
      l(Item.replyMsgTag`You replied to ${originalName}`)
    | (true, false) => l(Lingui.msg({message: "You replied"}))
    | (false, true) => l(Item.replyMsgTag`${replierDisplayName} replied to you`)
    | (false, false) if JsValue.isTruthy(originalName) =>
      l(Item.replyMsgTag`${replierDisplayName} replied to ${originalName}`)
    | (false, false) => l(Item.replyMsgTag`${replierDisplayName} replied`)
    }
  }
  <Item.ReplyButton
    label={props.onPress->Option.isSome
      ? l(Lingui.msg({message: "Scroll to the message this is replying to"}))
      : l(Lingui.msg({message: "A reply to a message sent before you joined"}))}
    disabled={props.onPress->Option.isNone}
    onPress={props.onPress}
    style={Style.Array([
      Ui.wFull,
      Ui.flexRow,
      Ui.alignCenter,
      Ui.gap2xs,
      Item.pb2xs,
      Item.ptXs,
      Style.Array(
        props.isFromSelf
          ? [Item.justifyEnd, DmEmojiUi.prMd]
          : [
              Ui.justifyStart,
              props.isGroupChat ? Item.numberStyle("paddingLeft", 20.0) : Item.plMd,
            ],
      ),
    ])}
  >
    {React.jsx(
      SvgIconArrowCornerDownRight.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded",
      dict{
        "size": JsValue.toUnknown("xs"),
        "style": JsValue.toUnknown(theme.atoms.text_contrast_medium),
      },
    )}
    <Ui.Text
      style={Style.Array([
        Ui.textXs,
        Ui.flexShrink,
        Style.Object(theme.atoms.text_contrast_medium),
      ])}
      numberOfLines=1.0
      emoji=true
    >
      {React.string(caption)}
    </Ui.Text>
  </Item.ReplyButton>
}

let \"ReplyCaption" = React.component(\"ReplyCaption")

type quoteProps = {
  replyTo: Item.reply,
  isFromSelf: bool,
  relatedProfiles: Util.relatedProfiles,
  onPress: option<unit => unit>,
}

let \"ReplyQuote" = (props: quoteProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let getReplyPreviewText = ReplyPreview.useReplyPreviewText()
  let senderDid = Item.senderDid(props.replyTo)
  let senderProfile = Item.useMaybeProfileShadow(
    senderDid->Option.flatMap(did => did !== "" ? props.relatedProfiles->Map.get(did) : None),
  )
  let isBlocked = senderProfile->Option.mapOr(false, BlockedAndMuted.isBlockedOrBlocking)
  let senderName = switch senderProfile {
  | Some(profile) if !isBlocked => Null.make(displayName(profile))
  | _ => Null.null
  }
  let tintColor = props.isFromSelf ? t.palette->Item.white : t.atoms.text->Ui.color
  let subtleColor = props.isFromSelf ? t.palette->Item.white : t.atoms.text_contrast_high->Ui.color
  let borderColor = props.isFromSelf
    ? Item.alpha(t.palette->Item.white, 0.5)
    : t.atoms->Item.borderContrastHigh->Item.borderColor
  let {text, subtle} = if isBlocked {
    {
      ReplyPreview.text: l(
        Lingui.msg({message: "(blocked message hidden)", comment: "A reply summary in chat"}),
      ),
      subtle: true,
    }
  } else {
    switch props.replyTo {
    | Item.Message(message) => getReplyPreviewText(message)
    | Item.BeforeJoined => {
        text: l(
          Lingui.msg({
            message: "(message sent before you joined)",
            comment: "A reply summary in chat",
          }),
        ),
        subtle: true,
      }
    | Item.Deleted(_) => {
        text: l(Lingui.msg({message: "(deleted message)", comment: "A reply summary in chat"})),
        subtle: true,
      }
    }
  }
  <Item.ReplyButton
    label={props.onPress->Option.isNone
      ? l(Lingui.msg({message: "Replied-to message was sent before you joined"}))
      : JsValue.isTruthy(senderName)
      ? l(Item.replyMsgTag`Replied-to message from ${senderName}, tap to scroll to it`)
      : l(Lingui.msg({message: "Replied-to message, tap to scroll to it"}))}
    disabled={props.onPress->Option.isNone}
    onPress={props.onPress}
    style={Style.Array([
      DmEmojiUi.mbXs,
      Item.roundedMd,
      Item.pSm,
      Item.numberStyle("paddingTop", Item.spaceSm -. 2.0),
      Item.flexCol,
      ConvoHeaderUi.alignStart,
      Ui.border,
      Style.Object(
        dict{
          "borderColor": JsValue.toUnknown(borderColor),
          "marginHorizontal": JsValue.toUnknown(-4.0),
        },
      ),
    ])}
  >
    {switch senderName {
    | Null.Value(senderName) if senderName !== "" =>
      <Ui.Text style={Style.Array([Ui.textXs, color(subtleColor)])} emoji=true numberOfLines=1.0>
        {React.string(senderName)}
      </Ui.Text>
    | _ => React.null
    }}
    <Ui.Text
      style={Style.Array([
        Ui.textSm,
        color(subtle ? subtleColor : tintColor),
        subtle ? Item.italic : Style.False,
      ])}
      emoji=true
      numberOfLines=2.0
    >
      {React.string(text)}
    </Ui.Text>
  </Item.ReplyButton>
}

let \"ReplyQuote" = React.component(\"ReplyQuote")
