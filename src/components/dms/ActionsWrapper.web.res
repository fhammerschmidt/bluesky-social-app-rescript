module Actions = DmMessageActionUi
let \"EMOJI_REACTION_LIMIT" = Actions.emojiReactionLimit
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView

type props = Actions.wrapperProps
type focusEvent = NativeEvents.focusEvent

module WebView = NativeView.Interactive

@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"
@module("#/alf") @scope("atoms") external mlXs: Style.t = "ml_xs"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"

let renderIconTrigger = (hostProps, isOpen, highlighted, showActions, theme: Ui.theme, icon) => {
  let showMenuTrigger = showActions || isOpen ? 1.0 : 0.0
  React.jsx(
    NativePressable.raw,
    dict{
      ...hostProps,
      "style": JsValue.toUnknown(
        Style.Array([
          Style.Object(dict{"opacity": JsValue.toUnknown(showMenuTrigger)}),
          DmEmojiUi.pXs,
          Ui.roundedFull,
          highlighted ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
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

let iconTrigger = (trigger: DmEmojiUi.triggerChild, showActions, theme, icon) =>
  if trigger.isNative {
    React.null
  } else {
    renderIconTrigger(
      trigger.props,
      trigger.control->Actions.isOpen,
      trigger.state.hovered || trigger.state.pressed,
      showActions,
      theme,
      icon,
    )
  }

let contextIconTrigger = (trigger: ContextMenuTypes.triggerChild, showActions, theme, icon) =>
  switch trigger {
  | ContextMenuTypes.Native(_) => React.null
  | Web({control, state, props}) =>
    renderIconTrigger(
      JsObject.omitBabelRest(props, []),
      control.isOpen->Option.getOr(false),
      state.hovered || state.pressed,
      showActions,
      theme,
      icon,
    )
  }

let \"ActionsWrapper" = (props: props) => {
  let viewRef = React.useRef(Null.null)
  let theme = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let convo = Actions.useConvoActive()
  let {currentAccount} = DmEmojiUi.useSession()
  let reactionsAvailable = Actions.useReactionsAvailable(convo, props.moderationOpts)
  let (showActions, setShowActions) = BadgeUi.useBoolState(false)
  let onMouseEnter = React.useCallback0(() => setShowActions(Value(true)))
  let onMouseLeave = React.useCallback0(() => setShowActions(Value(false)))
  let onFocus = React.useCallback0((event: focusEvent) =>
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
                  theme,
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
            contextIconTrigger(
              trigger,
              showActions,
              theme,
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
