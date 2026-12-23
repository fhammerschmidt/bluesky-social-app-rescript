module Animated = Bindings.Reanimated
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {
  embed: DmLexicon.joinLink,
  isFromSelf: bool,
  isGroupChat: bool,
  squaredTopCorner: bool,
  squaredBottomCorner: bool,
  highlightSV: Animated.sharedValue<float>,
}

type activeConvo = {convo: Util.convoWithDetails}
@module("#/state/messages/convo") external useConvoActive: unit => activeConvo = "useConvoActive"

@module("#/state/queries/join-links")
external isKnownJoinLinkPreview: unknown => bool = "isKnownJoinLinkPreview"

@get external previewCode: unknown => string = "code"

module ChatInviteRoot = {
  type props = {
    code: string,
    initialPreview: unknown,
    currentConvoId: string,
    hasFixedHeight: bool,
    children: React.element,
  }

  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Root"
}

module ChatInviteLoading = {
  type props = {style: Style.t}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Loading"
}

module ChatInviteUnavailable = {
  type props = {style: Style.t}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Unavailable"
}

module ChatInviteCard = {
  type props = {size: [#small]}
  @module("#/components/dms/ChatInvite") external make: React.component<props> = "Card"
}

module ChatInviteJoin = {
  @module("#/components/dms/ChatInvite")
  external make: React.component<dict<unknown>> = "JoinButton"
}

type inviteStatus = {status: string}

@module("#/components/dms/ChatInvite")
external useChatInvite: unit => inviteStatus = "useChatInvite"

let \"MessageItemInviteEmbedBody" = (_props: dict<unknown>) => {
  let {status} = useChatInvite()
  switch status {
  | "loading" => <ChatInviteLoading style=Ui.pyLg />
  | "available" =>
    <>
      <ChatInviteCard size=#small />
      {React.jsx(ChatInviteJoin.make, dict{})}
    </>
  | _ => <ChatInviteUnavailable style=Ui.pySm />
  }
}

let \"MessageItemInviteEmbedBody" = React.component(\"MessageItemInviteEmbedBody")
let borderRadius = 20.0
let squaredBorderRadius = 4.0
let cornerRadius = squared => JsValue.toUnknown(squared ? squaredBorderRadius : borderRadius)

let \"MessageItemInviteEmbed" = (props: props) => {
  let t = Ui.useTheme()
  let screen = Bindings.NativeDimensions.useWindowDimensions()
  let convo = useConvoActive()
  let isFromSelf = props.isFromSelf
  let highlightSV = props.highlightSV
  let restingColor = isFromSelf ? t.palette.primary_50 : t.palette.contrast_50
  let highlightColor = isFromSelf ? t.palette.primary_300 : t.palette.primary_100
  let interpolateColor = Animated.interpolateColorValue
  let highlightStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown(
        interpolateColor(highlightSV->Animated.get, [0.0, 1.0], [restingColor, highlightColor]),
      ),
    },
  ))

  let code = isKnownJoinLinkPreview(props.embed.joinLinkPreview)
    ? Some(props.embed.joinLinkPreview->previewCode)
    : None
  switch code {
  | Some(code) if JsValue.isTruthy(code) =>
    let radiiStyle = Style.Object(
      isFromSelf
        ? dict{
            "borderBottomRightRadius": cornerRadius(props.squaredBottomCorner),
            "borderTopRightRadius": cornerRadius(props.squaredTopCorner),
            "borderBottomLeftRadius": JsValue.toUnknown(borderRadius),
            "borderTopLeftRadius": JsValue.toUnknown(borderRadius),
          }
        : dict{
            "borderBottomLeftRadius": cornerRadius(props.squaredBottomCorner),
            "borderTopLeftRadius": cornerRadius(props.squaredTopCorner),
            "borderBottomRightRadius": JsValue.toUnknown(borderRadius),
            "borderTopRightRadius": JsValue.toUnknown(borderRadius),
          },
    )
    React.jsx(
      MessageContext.\"MessageContextProvider",
      {
        children: <View
          style={Style.Array([
            isFromSelf ? Ui.selfEnd : Ui.selfStart,
            !isFromSelf && props.isGroupChat ? Ui.mlSm : Style.False,
            Ui.native(
              Style.Object(
                dict{
                  "flexBasis": JsValue.toUnknown(0.0),
                  "width": JsValue.toUnknown(Math.min(screen.width, 600.0) /. 1.4),
                },
              ),
            ),
            Ui.web(
              Style.Object(
                dict{
                  "width": JsValue.toUnknown("100%"),
                  "minWidth": JsValue.toUnknown(280.0),
                  "maxWidth": JsValue.toUnknown(360.0),
                },
              ),
            ),
          ])}
        >
          <Animated.View
            style={Style.Array([Ui.pMd, Ui.gapMd, Ui.overflowHidden, radiiStyle, highlightStyle])}
          >
            <ChatInviteRoot
              code
              initialPreview={props.embed.joinLinkPreview}
              currentConvoId={convo.convo.view.id}
              hasFixedHeight=false
            >
              {React.jsx(\"MessageItemInviteEmbedBody", dict{})}
            </ChatInviteRoot>
          </Animated.View>
        </View>,
      },
    )
  | _ => React.null
  }
}

let \"MessageItemInviteEmbed" = React.memo(React.component(\"MessageItemInviteEmbed"))
