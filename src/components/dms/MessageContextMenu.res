module Ui = RescriptUi
module Style = NativeStyle
module Actions = DmMessageActionUi
let \"EMOJI_REACTION_LIMIT" = Actions.emojiReactionLimit
module Profile = ProfileModeration

type props = Actions.menuProps

type languagePrefs = {primaryLanguage: string}

@module("#/state/preferences/PreferenceProviders")
external useLanguagePrefs: unit => languagePrefs = "useLanguagePrefs"

@module("#/lib/hooks/useGoogleTranslate")
external useGoogleTranslate: unit => (string, string) => promise<unit> = "useGoogleTranslate"

@get external facets: DmLexicon.message => option<array<SdkRichText.facet>> = "facets"
@module("expo-clipboard") external setStringAsync: string => promise<unknown> = "setStringAsync"
@get external groupChatsDisable: PostUi.features => string = "GroupChatsDisable"
@get external nullableHandle: Profile.view => Nullable.t<string> = "handle"
type timeOptions = {timeStyle: [#short]}
@new external fromString: string => Date.t = "Date"

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, Date.t, timeOptions) => string = "formatDateTime"

let \"MessageContextMenu" = (props: props) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {currentAccount} = DmEmojiUi.useSession()
  let convo = Actions.useConvoActive()
  let {openDeleteMessage, openReportMessage} = MessageOverlays.useMessageDialogs()
  let {setReply} = MessageReplies.useMessageReplies()
  let langPrefs = useLanguagePrefs()
  let translate = useGoogleTranslate()
  let message = props.message
  let senderProfile = props.senderProfile
  let did = Actions.accountDid(currentAccount)
  let onReply = React.useCallback2(_ => setReply(message), (setReply, message))
  let onCloseAutoFocus = React.useCallback0(event =>
    if (
      JsValue.isTruthy(BrowserNavigation.activeElement) &&
      BrowserNavigation.activeElement !== Nullable.make(BrowserMedia.documentBody)
    ) {
      event->NativeWeb.preventFocusDefault
    }
  )
  let isFromSelf = message.sender->Nullable.toOption->Option.map(sender => sender.did) === did
  let features = ax->PostUi.features
  let isGroupChatEnabled = !(features->PostUi.enabled(features->groupChatsDisable))
  let reactionsAvailable = Actions.useReactionsAvailable(convo, props.moderationOpts)
  let onCopyMessage = React.useCallback3(_ => {
    let str = RichTextHelpers.richTextToString(
      SdkRichText.make({text: message.text, facets: message->facets}),
      true,
    )
    setStringAsync(str)->ignore
    Actions.toastWithOptions(l(Lingui.msg({message: "Copied to clipboard"})), {kind: #success})
  }, (l, message.text, message->facets))
  let onPressTranslateMessage = React.useCallback4(_ => {
    translate(message.text, langPrefs.primaryLanguage)->ignore
    ax->PostUi.metric(
      "translate",
      dict{
        "os": JsValue.toUnknown(NativeApi.Platform.os),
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
  <ContextMenu.RootView>
    {AppEnv.isNative && reactionsAvailable
      ? <ContextMenu.Auxiliary
          align={isFromSelf ? #right : #left}
          style={Style.Array([isFromSelf && isGroupChatEnabled ? Style.Null : Ui.mlSm])}
        >
          {React.jsx(EmojiReactionPicker.\"EmojiReactionPicker", {message, onEmojiSelect})}
        </ContextMenu.Auxiliary>
      : React.null}
    <ContextMenu.TriggerView
      label={l(Lingui.msg({message: "Message options"}))}
      contentLabel={l(
        Lingui.msgTag`Message from @${Lingui.Text(
          senderProfile
          ->Option.flatMap(sender => sender->nullableHandle->Nullable.toOption)
          ->Option.getOr("unknown"),
        )}: ${Lingui.Text(message.text)}`,
      )}
      swipeGesture=?props.swipeGesture
    >
      {props.children}
    </ContextMenu.TriggerView>
    <ContextMenu.OuterView
      align={isFromSelf ? #right : #left}
      label={l(
        Lingui.msgTag`Sent at ${Lingui.Text(
          formatDateTime(i18n, fromString(message.sentAt), {timeStyle: #short}),
        )}`,
      )}
      style={Style.Array([isFromSelf && isGroupChatEnabled ? Style.Null : Ui.mlSm])}
      onCloseAutoFocus
    >
      <ContextMenu.ItemView
        testID="messageDropdownReplyBtn" label={l(Lingui.msg({message: "Reply"}))} onPress=onReply
      >
        {ReactElements.RenderChild.node(
          <>
            <ContextMenu.ItemIconView
              icon={SvgIconArrowCornerDownRight.\"ArrowCornerDownRight_Stroke2_Corner2_Rounded"}
              position=#left
            />
            <ContextMenu.ItemTextView>
              {React.string(l(Lingui.msg({message: "Reply"})))}
            </ContextMenu.ItemTextView>
          </>,
        )}
      </ContextMenu.ItemView>
      {message.text->String.length > 0
        ? <>
            <ContextMenu.ItemView
              testID="messageDropdownTranslateBtn"
              label={l(Lingui.msg({message: "Translate"}))}
              onPress=onPressTranslateMessage
            >
              {ReactElements.RenderChild.node(
                <>
                  <ContextMenu.ItemIconView
                    icon={SvgIconLanguage.\"Language_Stroke2_Corner2_Rounded"} position=#left
                  />
                  <ContextMenu.ItemTextView>
                    {React.string(l(Lingui.msg({message: "Translate"})))}
                  </ContextMenu.ItemTextView>
                </>,
              )}
            </ContextMenu.ItemView>
            <ContextMenu.ItemView
              testID="messageDropdownCopyBtn"
              label={l(Lingui.msg({message: "Copy message text"}))}
              onPress=onCopyMessage
            >
              {ReactElements.RenderChild.node(
                <>
                  <ContextMenu.ItemIconView
                    icon={SvgIconClipboard.\"Clipboard_Stroke2_Corner2_Rounded"} position=#left
                  />
                  <ContextMenu.ItemTextView>
                    {React.string(l(Lingui.msg({message: "Copy message text"})))}
                  </ContextMenu.ItemTextView>
                </>,
              )}
            </ContextMenu.ItemView>
          </>
        : React.null}
      <ContextMenu.ItemView
        testID="messageDropdownDeleteBtn"
        label={l(Lingui.msg({message: "Delete message for me"}))}
        onPress={_ => openDeleteMessage(message)}
      >
        {ReactElements.RenderChild.node(
          <>
            <ContextMenu.ItemIconView
              icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} position=#left
            />
            <ContextMenu.ItemTextView>
              {React.string(l(Lingui.msg({message: "Delete for me"})))}
            </ContextMenu.ItemTextView>
          </>,
        )}
      </ContextMenu.ItemView>
      {!isFromSelf
        ? <ContextMenu.ItemView
            testID="messageDropdownReportBtn"
            label={l(Lingui.msg({message: "Report message"}))}
            onPress={_ => openReportMessage(message, senderProfile)}
          >
            {ReactElements.RenderChild.node(
              <>
                <ContextMenu.ItemIconView
                  icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"} position=#left
                />
                <ContextMenu.ItemTextView>
                  {React.string(l(Lingui.msg({message: "Report"})))}
                </ContextMenu.ItemTextView>
              </>,
            )}
          </ContextMenu.ItemView>
        : React.null}
    </ContextMenu.OuterView>
  </ContextMenu.RootView>
}

let \"MessageContextMenu" = React.memo(React.component(\"MessageContextMenu"))
