module C = MessageComposerUi
module Style = NativeStyle
module Animated = Reanimated
module View = NativeView
module Ui = RescriptUi

let minHeight = 40.0
let \"MAX_DM_GRAPHEME_LENGTH" = C.maxDmGraphemeLength
type embed = MessageInputEmbed.messageEmbedState
type replyTag = {@as("$type") tag: string}

type props = {
  textInputId?: string,
  onSendMessage: (string, option<embed>, option<ConvoStateTypes.message>) => unit,
  messageEmbed: option<embed>,
  setEmbed: option<string> => unit,
  children?: React.element,
  loading?: bool,
}

type containerProps = {children: React.element}

let \"ComposerContainer" = (props: containerProps) => {
  let {bottom: bottomInset} = NativeSafeArea.useInsets()
  let {progress} = NativeKeyboardController.useAnimation()
  let t = Ui.useTheme()
  let horizontalPadding = MessageComposerLayout.getMessageComposerHorizontalPadding(bottomInset)
  let interpolate = Animated.interpolateWithConfigValue
  let \"Extrapolation" = Animated.extrapolation
  let animatedContainerStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "paddingHorizontal": JsValue.toUnknown(
        interpolate(
          progress->Animated.get,
          [0.0, 1.0],
          horizontalPadding,
          {
            extrapolateRight: \"Extrapolation".clamp,
            extrapolateLeft: \"Extrapolation".clamp,
          },
        ),
      ),
    },
  ))
  if C.isLiquidGlass {
    <C.ScrollEdgeEffect edge=#bottom effect=#soft>
      <Animated.View style={Style.Array([Ui.wFull, animatedContainerStyle, C.pbLg])}>
        {props.children}
      </Animated.View>
    </C.ScrollEdgeEffect>
  } else {
    <>
      {React.jsxKeyed(
        C.Gradient.make,
        {
          style: C.platformStyle({
            native: C.nativeGradientStyle(),
            web: Style.Array([
              C.ptXs,
              C.plLg,
              Style.Object(
                dict{"paddingBottom": JsValue.toUnknown(C.tokens.space.lg +. bottomInset)},
              ),
              Ui.prSm,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(`calc(100% - ${Float.toString(C.tokens.space.sm)}px)`),
                },
              ),
            ]),
          }),
          start: [0.5, 0.0],
          end: [0.5, 1.0],
          colors: [
            C.alpha(t.atoms.bg->Ui.backgroundColor, 0.0),
            C.alpha(t.atoms.bg->Ui.backgroundColor, 0.8),
            t.atoms.bg->Ui.backgroundColor,
          ],
          children: props.children,
        },
        ~key=t->C.themeName,
        (),
      )}
      {if AppEnv.isNative {
        <View
          style={Style.Array([
            Style.Object(t.atoms.bg),
            Ui.absolute,
            C.left0,
            C.right0,
            Style.Object(
              dict{
                "top": JsValue.toUnknown("100%"),
                "height": JsValue.toUnknown(bottomInset +. 1.0),
                "marginTop": JsValue.toUnknown(-1.0),
              },
            ),
          ])}
        />
      } else {
        React.null
      }}
    </>
  }
}

let \"ComposerContainer" = React.component(\"ComposerContainer")

module ComposerContainer = {
  let make = \"ComposerContainer"
}

type submitProps = {onPress: unit => unit, disabled: bool, loading: bool}

let \"SubmitButton" = (props: submitProps) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  <C.PressableScale
    accessibilityRole=#button
    accessibilityLabel={l(Lingui.msg({message: "Send message"}))}
    accessibilityHint=""
    hitSlop=Ui.hitSlop10
    targetScale=0.95
    style={Style.Array([
      Ui.roundedFull,
      Ui.alignCenter,
      Ui.justifyCenter,
      Style.Object(
        dict{"height": JsValue.toUnknown(minHeight), "width": JsValue.toUnknown(minHeight)},
      ),
    ])}
    onPress=props.onPress
    disabled=props.disabled
  >
    <C.Glass
      pointerEvents=#none
      glassEffectStyle=#regular
      style={Style.Array([Ui.absolute, C.inset0, Ui.roundedFull])}
      tintColor={props.disabled ? t.palette->C.contrast100 : t.palette.primary_500}
      fallbackStyle={Style.Object(
        dict{
          "backgroundColor": JsValue.toUnknown(
            props.disabled ? t.palette->C.contrast100 : t.palette.primary_500,
          ),
        },
      )}
    />
    {props.loading
      ? <C.Loader size=#md fill={t.palette->C.white} style={Style.Array([GroupChatJoinUi.mb2xs])} />
      : React.jsx(
          SvgIconPaperPlane.\"PaperPlaneVertical_Filled_Stroke2_Corner1_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(t.palette->C.white),
            "style": JsValue.toUnknown(Style.Array([Ui.relative, Ui.z10, GroupChatJoinUi.mb2xs])),
          },
        )}
  </C.PressableScale>
}

let \"SubmitButton" = React.component(\"SubmitButton")

module SubmitButton = {
  let make = \"SubmitButton"
}

let withApi = (ref: React.ref<Nullable.t<ComposerEditor.internalApi>>, f) =>
  switch ref.current {
  | Nullable.Value(api) => f(api)
  | _ => ()
  }

let withInput = (ref, f) =>
  withApi(ref, api =>
    switch api.ComposerEditor.input {
    | Some(input) => f(input)
    | _ => ()
    }
  )

let \"MessageComposer" = (props: props) => {
  let {?textInputId, messageEmbed, setEmbed, onSendMessage, ?children} = props
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let haptics = C.useHaptics()
  let {needsEmailVerification} = EmailVerification.useEmail()
  let loading = props.loading->Option.getOr(false)
  let editable = !needsEmailVerification && !loading
  let {getDraft, clearDraft} = MessageDrafts.useMessageDraft()
  let composerInternalApiRef = ComposerEditor.useComposerInternalApiRef()
  let replies = MessageReplies.useMessageReplies()
  let replyTo = replies->C.rawReply
  let clearReply = replies.clearReply
  let (text, setText) = C.useTextState(getDraft)
  MessageDrafts.useSaveMessageDraft(text)
  let route = C.useRoute()
  let navigation = C.useNavigation()
  let pendingText = route.params.text
  let stagePendingText = ReactState.useStringEffectEvent(pending =>
    withApi(composerInternalApiRef, composerApi => {
      let nextText = text != "" ? `${text}\n${pending}` : pending
      composerApi.clear()
      composerApi.insert(nextText)
      setText(nextText)
      navigation->C.setParams({text: None})
    })
  )
  React.useEffect2(() => {
    switch pendingText {
    | Some(pending) if JsValue.isTruthy(pending) && editable => stagePendingText(pending)
    | _ => ()
    }
    None
  }, (pendingText, editable))
  React.useEffect2(() => {
    if JsValue.isTruthy(replyTo) {
      withInput(composerInternalApiRef, input => input.Tapper.focus())
    }
    None
  }, (replyTo, composerInternalApiRef))
  React.useEffect2(() => {
    if C.isWeb && editable {
      withInput(composerInternalApiRef, input => input.Tapper.focus())
    }
    None
  }, (editable, composerInternalApiRef))
  let blur = C.useNonReactiveCallback(() =>
    withInput(composerInternalApiRef, input => input.Tapper.blur())
  )
  let \"IS_ANDROID" = C.isAndroid
  NativeKeyboardController.useHandler({
    onEnd: @directive("'worklet'") evt => {
      if \"IS_ANDROID" && evt.progress == 0.0 {
        Animated.scheduleOnRN(blur)
      }
    },
  })
  let submitDisabled = !editable || (!JsValue.isTruthy(messageEmbed) && text->String.trim == "")
  let isSubmittingRef = React.useRef(false)
  let onSubmit = (message, embed, replyTo) => {
    if (
      editable &&
      (JsValue.isTruthy(embed) || message->String.trim != "") &&
      !isSubmittingRef.current
    ) {
      let graphemeCount = C.countGraphemes(message)
      if graphemeCount > \"MAX_DM_GRAPHEME_LENGTH" {
        C.toast(
          l(
            Lingui.msgTag`Message is too long (${Lingui.Number(
              Int.toFloat(graphemeCount),
            )}/${Lingui.Number(Int.toFloat(\"MAX_DM_GRAPHEME_LENGTH"))})`,
          ),
          {kind: #error},
        )
      } else {
        isSubmittingRef.current = true
        clearDraft()
        haptics->C.confirm
        setEmbed(None)
        clearReply()
        withApi(composerInternalApiRef, api => api.clear())
        if C.isWeb {
          withInput(composerInternalApiRef, input => input.Tapper.focus())
        }
        C.requestFrame(() => {
          isSubmittingRef.current = false
          onSendMessage(
            message,
            embed,
            switch replyTo {
            | Nullable.Value(replyTo) =>
              Some(
                GroupChatQueryTypes.copyUpdate(replyTo, (): replyTag => {
                  tag: "chat.bsky.convo.defs#messageView",
                }),
              )
            | _ => None
            },
          )
        })->ignore
      }
    }
  }
  let isFlushingAutocorrectSuggestion = React.useRef(false)
  let handleSubmit = () => {
    if C.isIos {
      isFlushingAutocorrectSuggestion.current = true
      Timer.setTimeout(() => {
        if isFlushingAutocorrectSuggestion.current {
          isFlushingAutocorrectSuggestion.current = false
          onSubmit(text, messageEmbed, replyTo)
        }
      }, 20.0)->ignore
    } else {
      onSubmit(text, messageEmbed, replyTo)
    }
  }
  let handleChange = nextText =>
    if C.isIos && isFlushingAutocorrectSuggestion.current {
      isFlushingAutocorrectSuggestion.current = false
      onSubmit(nextText, messageEmbed, replyTo)
    } else {
      setText(nextText)
    }
  <ComposerContainer>
    <C.AnchorView
      collapsable=false
      ref={C.nativeRef(node =>
        withApi(composerInternalApiRef, api => api.setAutocompleteAnchor(node))
      )}
    >
      <C.GlassContainer
        style={Style.Array([Ui.wFull, Ui.flexRow, Ui.gapSm, Ui.alignEnd])} spacing=C.tokens.space.sm
      >
        <C.Glass
          isInteractive=true
          glassEffectStyle=#regular
          style={Style.Array([
            Ui.flex1,
            C.roundedXl,
            Style.Object(dict{"minHeight": JsValue.toUnknown(minHeight)}),
          ])}
          tintColor=t.palette.contrast_50
          fallbackStyle={Style.Array([Style.Object(t.atoms->C.bgContrast50)])}
        >
          {children->Option.getOr(C.undefinedElement)}
          <View style={Style.Array([Ui.flex1])}>
            {if C.isWeb && !loading {
              <C.EmojiRoot
                onEmojiSelect={emoji =>
                  withApi(composerInternalApiRef, api => api.insert(emoji.native_))}
                nextFocusRef={() =>
                  switch composerInternalApiRef.current {
                  | Nullable.Value(api) =>
                    switch api.input {
                    | Some(input) => input.Tapper.element
                    | _ => Nullable.undefined
                    }
                  | _ => Nullable.undefined
                  }}
              >
                <C.EmojiTrigger label={l(Lingui.msg({message: "Open emoji picker"}))}>
                  {({props: triggerProps, state, control}) =>
                    React.jsx(
                      NativePressable.raw,
                      dict{
                        ...triggerProps,
                        "style": JsValue.toUnknown(
                          Style.Array([
                            Ui.overflowHidden,
                            Ui.absolute,
                            Ui.roundedFull,
                            Ui.alignCenter,
                            Ui.justifyCenter,
                            C.z30,
                            Style.Object(
                              dict{
                                "height": JsValue.toUnknown(20.0),
                                "width": JsValue.toUnknown(20.0),
                                "top": JsValue.toUnknown(10.0),
                                "right": JsValue.toUnknown(10.0),
                              },
                            ),
                          ]),
                        ),
                        "children": JsValue.toUnknown(
                          React.jsx(
                            SvgIconEmoji.\"EmojiArc_Stroke2_Corner0_Rounded",
                            dict{
                              "size": JsValue.toUnknown("md"),
                              "style": JsValue.toUnknown(
                                state.hovered || state.focused || state.pressed || control.isOpen
                                  ? dict{"color": JsValue.toUnknown(t.palette.primary_500)}
                                  : t.atoms.text_contrast_high,
                              ),
                            },
                          ),
                        ),
                      },
                    )}
                </C.EmojiTrigger>
                {React.jsx(C.emojiPicker, dict{})}
              </C.EmojiRoot>
            } else {
              React.null
            }}
            <ComposerEditor
              nativeID=?textInputId
              label={l(Lingui.msg({message: "Message input field"}))}
              placeholder={loading
                ? l(Lingui.msg({message: "Loading chat…", context: "placeholder"}))
                : l(Lingui.msg({message: "Message", context: "description"}))}
              autocompletePlacement=#"top-start"
              internalApiRef={ReactRef.Object(composerInternalApiRef)}
              defaultValue=text
              editable
              maxRows=12.0
              outerStyle={Style.Array([Ui.flex1])}
              contentTextStyle={Style.Array([Ui.textMd, Ui.leadingSnug])}
              contentPaddingStyle={{
                paddingLeft: 16.0,
                paddingTop: 10.0,
                paddingBottom: 10.0,
                paddingRight: 16.0 +. C.platformNumber({web: 20.0, default_: 0.0}),
              }}
              onChange=handleChange
              onFacetCommitted={facet =>
                if (
                  facet.kind == "url" &&
                    (UrlHelpers.isBskyPostUrl(facet.value) ||
                    UrlHelpers.isBskyChatInviteUrl(facet.value))
                ) {
                  setEmbed(Some(facet.value))
                }}
              onRequestSubmit={req => {
                switch req {
                | ComposerEditor.Web({shiftKey: true}) => ()
                | Web({nativeEvent}) =>
                  BrowserNavigation.preventKeyDefault(nativeEvent)
                  handleSubmit()
                | Native({nativeEvent}) =>
                  NativeTextInput.Field.preventEditingDefault(nativeEvent)
                  handleSubmit()
                }
              }}
            />
          </View>
        </C.Glass>
        <SubmitButton onPress=handleSubmit disabled=submitDisabled loading />
      </C.GlassContainer>
    </C.AnchorView>
  </ComposerContainer>
}

let \"MessageComposer" = React.component(\"MessageComposer")

let make = \"MessageComposer"
