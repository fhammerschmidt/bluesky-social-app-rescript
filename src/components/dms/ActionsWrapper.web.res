module Lingui = Bindings.Lingui
module Actions = DmMessageActionUi
let \"EMOJI_REACTION_LIMIT" = Actions.emojiReactionLimit
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = Actions.wrapperProps
type focusNativeEvent = {relatedTarget: Nullable.t<unknown>}
type focusEvent = {nativeEvent: focusNativeEvent}

module WebView = {
  type props = {
    onMouseEnter: unit => unit,
    onMouseLeave: unit => unit,
    onFocus: focusEvent => unit,
    onBlur: unit => unit,
    style: Style.t,
    ref: React.ref<Null.t<unknown>>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@module("react-native") external pressable: React.component<dict<unknown>> = "Pressable"
@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"
@module("#/alf") @scope("atoms") external mlXs: Style.t = "ml_xs"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"

let iconTrigger = (trigger: DmEmojiUi.triggerChild, showActions, theme: Ui.theme, icon) =>
  if trigger.isNative {
    React.null
  } else {
    let showMenuTrigger = showActions || trigger.control->Actions.isOpen ? 1.0 : 0.0
    React.jsx(
      pressable,
      dict{
        ...trigger.props,
        "style": JsValue.toUnknown(
          Style.Array([
            Style.Object(dict{"opacity": JsValue.toUnknown(showMenuTrigger)}),
            DmEmojiUi.pXs,
            Ui.roundedFull,
            trigger.state.hovered || trigger.state.pressed
              ? Style.Object(theme.atoms.bg_contrast_25)
              : Style.False,
          ]),
        ),
        "children": JsValue.toUnknown(
          React.jsx(
            icon,
            dict{
              "size": JsValue.toUnknown("md"),
              "style": JsValue.toUnknown(theme.atoms.text_contrast_medium),
            },
          ),
        ),
      },
    )
  }

let \"ActionsWrapper" = (props: props) => {
  let viewRef = React.useRef(Null.null)
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let convo = Actions.useConvoActive()
  let {currentAccount} = DmEmojiUi.useSession()
  let reactionsAvailable = Actions.useReactionsAvailable(convo, props.moderationOpts)
  let (showActions, setShowActions) = BadgeUi.useBoolState(false)
  let onMouseEnter = React.useCallback0(() => setShowActions(Value(true)))
  let onMouseLeave = React.useCallback0(() => setShowActions(Value(false)))
  let onFocus = React.useCallback0(event =>
    if event.nativeEvent.relatedTarget->Nullable.toOption->Option.isSome {
      setShowActions(Value(true))
    }
  )
  let message = props.message
  let did = Actions.accountDid(currentAccount)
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
  <WebView
    onMouseEnter
    onMouseLeave
    onFocus
    onBlur=onMouseLeave
    style={Style.Array([Ui.flex1, props.isFromSelf ? Ui.flexRow : Ui.flexRowReverse])}
    ref=viewRef
  >
    <View
      style={Style.Array([
        Ui.justifyCenter,
        Ui.flexRow,
        Ui.alignCenter,
        props.isFromSelf
          ? Style.Array([
              mrXs,
              Style.Object(dict{"marginLeft": JsValue.toUnknown("auto")}),
              Ui.flexRowReverse,
            ])
          : Style.Array([mlXs, Style.Object(dict{"marginRight": JsValue.toUnknown("auto")})]),
      ])}
    >
      {reactionsAvailable
        ? React.jsx(
            EmojiReactionPicker.\"EmojiReactionPicker",
            {
              message,
              onEmojiSelect,
              children: trigger =>
                iconTrigger(
                  trigger,
                  showActions,
                  t,
                  SvgIconEmoji.\"EmojiSmile_Stroke2_Corner0_Rounded",
                ),
            },
          )
        : React.null}
      {React.jsx(
        MessageContextMenu.\"MessageContextMenu",
        {
          message,
          senderProfile: props.senderProfile,
          moderationOpts: props.moderationOpts,
          children: trigger =>
            iconTrigger(
              trigger,
              showActions,
              t,
              SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
            ),
        },
      )}
    </View>
    <View
      style={Style.Array([
        Style.Object(dict{"maxWidth": JsValue.toUnknown(Util.\"MESSAGE_BUBBLE_MAX_WIDTH")}),
        props.isFromSelf ? Ui.alignEnd : alignStart,
      ])}
    >
      {props.children}
    </View>
  </WebView>
}

let \"ActionsWrapper" = React.component(\"ActionsWrapper")
