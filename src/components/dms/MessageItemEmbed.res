module Animated = Bindings.Reanimated
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {
  embed: DmLexicon.recordEmbed,
  isFromSelf: bool,
  isGroupChat: bool,
  squaredTopCorner: bool,
  squaredBottomCorner: bool,
  highlightSV: Animated.sharedValue<float>,
}

module Embed = {
  type props = {
    embed: DmLexicon.recordEmbed,
    allowNestedQuotes: bool,
    viewContext: string,
    style: Style.t,
  }

  @module("#/components/Post/Embed/PostEmbed") external make: React.component<props> = "Embed"
}

@module("#/components/Post/Embed/PostEmbed") @scope("PostEmbedViewContext")
external chatMessage: string = "ChatMessage"

let borderRadius = 20.0
let squaredBorderRadius = 4.0
let cornerRadius = squared => JsValue.toUnknown(squared ? squaredBorderRadius : borderRadius)

let \"MessageItemEmbed" = (props: props) => {
  let t = Ui.useTheme()
  let screen = Bindings.NativeDimensions.useWindowDimensions()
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
  let radiiStyle = Style.Object(
    isFromSelf
      ? dict{
          "borderBottomRightRadius": cornerRadius(props.squaredBottomCorner),
          "borderTopRightRadius": cornerRadius(props.squaredTopCorner),
        }
      : dict{
          "borderBottomLeftRadius": cornerRadius(props.squaredBottomCorner),
          "borderTopLeftRadius": cornerRadius(props.squaredTopCorner),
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
          style={Style.Array([Ui.roundedXl, Ui.overflowHidden, radiiStyle, highlightStyle])}
        >
          <Embed
            embed={props.embed}
            allowNestedQuotes=true
            viewContext=chatMessage
            style={Style.Array([Ui.roundedXl, Ui.overflowHidden, Ui.border0, radiiStyle])}
          />
        </Animated.View>
      </View>,
    },
  )
}

let \"MessageItemEmbed" = React.memo(React.component(\"MessageItemEmbed"))
