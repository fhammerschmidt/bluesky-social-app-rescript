module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Actions = DmMessageActionUi
let \"EMOJI_REACTION_LIMIT" = Actions.emojiReactionLimit
module Profile = Bindings.ProfileModeration

type props = Actions.menuProps

type dialogs = {
  openDeleteMessage: DmLexicon.message => unit,
  openReportMessage: (DmLexicon.message, option<Profile.view>) => unit,
}

@module("#/components/dms/MessageOverlays")
external useMessageDialogs: unit => dialogs = "useMessageDialogs"

type languagePrefs = {primaryLanguage: string}
@module("#/state/preferences") external useLanguagePrefs: unit => languagePrefs = "useLanguagePrefs"

@module("#/lib/hooks/useGoogleTranslate")
external useGoogleTranslate: unit => (string, string) => promise<unit> = "useGoogleTranslate"

@get external facets: DmLexicon.message => option<array<Bindings.RichText.facet>> = "facets"
@module("expo-clipboard") external setStringAsync: string => promise<unknown> = "setStringAsync"
@module("react-native") @scope("Platform") external os: string = "OS"
@get external groupChatsDisable: PostUi.features => string = "GroupChatsDisable"
@module("#/env") external isNative: bool = "IS_NATIVE"
@get external nullableHandle: Profile.view => Nullable.t<string> = "handle"
type timeOptions = {timeStyle: [#short]}
@new external fromString: string => Date.t = "Date"

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, Date.t, timeOptions) => string = "formatDateTime"

type webEvent
type documentElement
@val @scope("document") external activeElement: Nullable.t<documentElement> = "activeElement"
@val @scope("document") external documentBody: Nullable.t<documentElement> = "body"
@send external preventDefault: webEvent => unit = "preventDefault"

module Root = {
  type props = {children: React.element}
  @module("#/components/ContextMenu") external make: React.component<props> = "Root"
}

module Auxiliary = {
  type props = {align: [#left | #right], style: Style.t, children: React.element}
  @module("#/components/ContextMenu") external make: React.component<props> = "AuxiliaryView"
}

module Trigger = {
  type props = {
    label: string,
    contentLabel: string,
    swipeGesture: option<Actions.panGesture>,
    children: DmEmojiUi.triggerChild => React.element,
  }

  @module("#/components/ContextMenu") external make: React.component<props> = "Trigger"
}

module Outer = {
  type props = {
    align: [#left | #right],
    label: string,
    style: Style.t,
    onCloseAutoFocus: webEvent => unit,
    children: React.element,
  }

  @module("#/components/ContextMenu") external make: React.component<props> = "Outer"
}

module Item = {
  type props = {testID: string, label: string, onPress: unit => unit, children: React.element}
  @module("#/components/ContextMenu") external make: React.component<props> = "Item"
}

module ItemIcon = {
  type props = {icon: TEMPLATE.icon, position: [#left]}
  @module("#/components/ContextMenu") external make: React.component<props> = "ItemIcon"
}

module ItemText = {
  type props = {children: React.element}
  @module("#/components/ContextMenu") external make: React.component<props> = "ItemText"
}

let \"MessageContextMenu" = (props: props) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = DmEmojiUi.useSession()
  let convo = Actions.useConvoActive()
  let {openDeleteMessage, openReportMessage} = useMessageDialogs()
  let {setReply} = MessageReplies.useMessageReplies()
  let langPrefs = useLanguagePrefs()
  let translate = useGoogleTranslate()
  let message = props.message
  let senderProfile = props.senderProfile
  let did = Actions.accountDid(currentAccount)
  let onReply = React.useCallback2(() => setReply(message), (setReply, message))
  let onCloseAutoFocus = React.useCallback0(event =>
    if JsValue.isTruthy(activeElement) && activeElement !== documentBody {
      event->preventDefault
    }
  )
  let isFromSelf = message.sender->Nullable.toOption->Option.map(sender => sender.did) === did
  let features = ax->PostUi.features
  let isGroupChatEnabled = !(features->PostUi.enabled(features->groupChatsDisable))
  let reactionsAvailable = Actions.useReactionsAvailable(convo, props.moderationOpts)
  let onCopyMessage = React.useCallback3(() => {
    let str = RichTextHelpers.richTextToString(
      Bindings.RichText.make({text: message.text, facets: message->facets}),
      true,
    )
    setStringAsync(str)->ignore
    Actions.toastWithOptions(l(Lingui.msg({message: "Copied to clipboard"})), {kind: #success})
  }, (l, message.text, message->facets))
  let onPressTranslateMessage = React.useCallback4(() => {
    translate(message.text, langPrefs.primaryLanguage)->ignore
    ax->PostUi.metric(
      "translate",
      dict{
        "os": JsValue.toUnknown(os),
        "possibleSourceLanguages": JsValue.toUnknown([]),
        "expectedTargetLanguage": JsValue.toUnknown(langPrefs.primaryLanguage),
        "textLength": JsValue.toUnknown(message.text->String.length),
        "googleTranslate": JsValue.toUnknown(true),
      },
    )
  }, (ax, langPrefs.primaryLanguage, message.text, translate))
  let onEmojiSelect = React.useCallback4(emoji => {
    let currentDid = Actions.accountDid(currentAccount)
    if Actions.alreadyReacted(message, currentDid, emoji) {
      convo
      ->Actions.removeReaction(message->Actions.messageId, emoji)
      ->Actions.catchReaction(() =>
        Actions.toast(l(Lingui.msg({message: "Failed to remove emoji reaction"})))
      )
      ->ignore
    } else if Util.hasReachedReactionLimit(message, currentDid) {
      Actions.toastWithOptions(
        l(
          Lingui.msgTag`You cannot add more than ${Lingui.Text(
            Actions.pluralLimit(
              {limit: \"EMOJI_REACTION_LIMIT"},
              {one: "# emoji reaction", other: "# emoji reactions"},
            ),
          )}`,
        ),
        {kind: #info},
      )
    } else {
      convo
      ->Actions.addReaction(message->Actions.messageId, emoji)
      ->Actions.catchReaction(() =>
        Actions.toastWithOptions(
          l(Lingui.msg({message: "Failed to add emoji reaction"})),
          {kind: #error},
        )
      )
      ->ignore
    }
  }, (l, convo, message, did))
  <Root>
    {isNative && reactionsAvailable
      ? <Auxiliary
          align={isFromSelf ? #right : #left}
          style={Style.Array([isFromSelf && isGroupChatEnabled ? Style.Null : Ui.mlSm])}
        >
          {React.jsx(EmojiReactionPicker.\"EmojiReactionPicker", {message, onEmojiSelect})}
        </Auxiliary>
      : React.null}
    <Trigger
      label={l(Lingui.msg({message: "Message options"}))}
      contentLabel={l(
        Lingui.msgTag`Message from @${Lingui.Text(
          senderProfile
          ->Option.flatMap(sender => sender->nullableHandle->Nullable.toOption)
          ->Option.getOr("unknown"),
        )}: ${Lingui.Text(message.text)}`,
      )}
      swipeGesture={props.swipeGesture}
    >
      {props.children}
    </Trigger>
    <Outer
      align={isFromSelf ? #right : #left}
      label={l(
        Lingui.msgTag`Sent at ${Lingui.Text(
          formatDateTime(i18n, fromString(message.sentAt), {timeStyle: #short}),
        )}`,
      )}
      style={Style.Array([isFromSelf && isGroupChatEnabled ? Style.Null : Ui.mlSm])}
      onCloseAutoFocus
    >
      <Item
        testID="messageDropdownReplyBtn" label={l(Lingui.msg({message: "Reply"}))} onPress=onReply
      >
        <ItemIcon
          icon={SvgIconArrowCornerDownRight.\"ArrowCornerDownRight_Stroke2_Corner2_Rounded"}
          position=#left
        />
        <ItemText>{React.string(l(Lingui.msg({message: "Reply"})))}</ItemText>
      </Item>
      {message.text->String.length > 0
        ? <>
            <Item
              testID="messageDropdownTranslateBtn"
              label={l(Lingui.msg({message: "Translate"}))}
              onPress=onPressTranslateMessage
            >
              <ItemIcon icon={SvgIconLanguage.\"Language_Stroke2_Corner2_Rounded"} position=#left />
              <ItemText>{React.string(l(Lingui.msg({message: "Translate"})))}</ItemText>
            </Item>
            <Item
              testID="messageDropdownCopyBtn"
              label={l(Lingui.msg({message: "Copy message text"}))}
              onPress=onCopyMessage
            >
              <ItemIcon
                icon={SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded"} position=#left
              />
              <ItemText>{React.string(l(Lingui.msg({message: "Copy message text"})))}</ItemText>
            </Item>
          </>
        : React.null}
      <Item
        testID="messageDropdownDeleteBtn"
        label={l(Lingui.msg({message: "Delete message for me"}))}
        onPress={() => openDeleteMessage(message)}
      >
        <ItemIcon icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} position=#left />
        <ItemText>{React.string(l(Lingui.msg({message: "Delete for me"})))}</ItemText>
      </Item>
      {!isFromSelf
        ? <Item
            testID="messageDropdownReportBtn"
            label={l(Lingui.msg({message: "Report message"}))}
            onPress={() => openReportMessage(message, senderProfile)}
          >
            <ItemIcon icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"} position=#left />
            <ItemText>{React.string(l(Lingui.msg({message: "Report"})))}</ItemText>
          </Item>
        : React.null}
    </Outer>
  </Root>
}

let \"MessageContextMenu" = React.memo(React.component(\"MessageContextMenu"))
