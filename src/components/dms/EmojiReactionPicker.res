module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView

type props = DmEmojiUi.reactionProps
type layout = NativeEvents.size
@module("react") external useLayoutState: layout => (layout, layout => unit) = "useState"
type spaces = {xs: float}
type tokens = {space: spaces}
@module("#/alf") external tokens: tokens = "tokens"
type position = {x: float, y: float, height: float, width: float}

module LayoutView = NativeView.LayoutWithStyle

module Item = {
  type props = {
    position: position,
    label: string,
    onPress: unit => unit,
    unstyled: bool,
    disabled: bool,
    children: bool => React.element,
  }

  @module("#/components/ContextMenu") external make: React.component<props> = "Item"
}

let number = n => JsValue.toUnknown(n)
let size40 = () => Style.Object(dict{"height": number(40.0), "width": number(40.0)})
let background = color => Style.Object(dict{"backgroundColor": JsValue.toUnknown(color)})

let measured = (measurement, get) =>
  measurement
  ->Null.toOption
  ->Option.map(get)
  ->Option.getOr(0.0)

let \"EmojiReactionPicker" = (props: props) => {
  let l = Lingui.useLingui().translate
  let {currentAccount} = DmEmojiUi.useSession()
  let theme = Ui.useTheme()
  let message = props.message
  let did = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let isFromSelf = message.sender->Nullable.toOption->Option.map(sender => sender.did) === did
  let {measurement, close} = ContextMenuContext.useContextMenuContext()
  let {align, xOffset} = ContextMenuContext.useContextMenuMenuContext()
  let (layout, setLayout) = useLayoutState({width: 0.0, height: 0.0})
  let {width: screenWidth} = NativeDimensions.useWindowDimensions()
  let position = React.useMemo5(() => {
    x: align == #left
      ? measured(measurement, m => m.x) +. xOffset
      : measured(measurement, m => m.x) +. measured(measurement, m => m.width) -. layout.width,
    y: measured(measurement, m => m.y) -. tokens.space.xs -. layout.height,
    height: layout.height,
    width: layout.width,
  }, (measurement, align, xOffset, screenWidth, layout))
  let limitReacted = Util.hasReachedReactionLimit(message, did)
  let bgColor = theme.scheme == #light ? theme.atoms.bg : theme.atoms.bg_contrast_25
  <LayoutView
    onLayout={evt => setLayout(evt.nativeEvent["layout"])}
    style={Style.Array([
      Style.Object(bgColor),
      Ui.roundedFull,
      Ui.absolute,
      Style.Object(dict{"bottom": JsValue.toUnknown("100%")}),
      isFromSelf ? DmEmojiUi.right0 : DmEmojiUi.left0,
      Ui.flexRow,
      DmEmojiUi.pXs,
      Ui.gapXs,
      DmEmojiUi.mbXs,
      Ui.z20,
      Ui.border,
      Style.Object(theme.atoms.border_contrast_low),
      DmEmojiUi.shadowMd,
    ])}
  >
    {DmEmojiUi.emojis
    ->Array.map(emoji => {
      let alreadyReacted = Util.hasAlreadyReacted(message, did, emoji)
      React.jsxKeyed(
        Item.make,
        {
          position,
          label: l(Lingui.msgTag`React with ${Lingui.Text(emoji)}`),
          onPress: () => props.onEmojiSelect(emoji),
          unstyled: true,
          disabled: limitReacted ? !alreadyReacted : false,
          children: hovered =>
            <View
              style={Style.Array([
                Ui.roundedFull,
                hovered
                  ? background(
                      alreadyReacted
                        ? theme.palette->DmEmojiUi.negative100
                        : theme.palette.primary_500,
                    )
                  : alreadyReacted
                  ? background(theme.palette->DmEmojiUi.primary200)
                  : Style.Object(bgColor),
                size40(),
                Ui.justifyCenter,
                Ui.alignCenter,
              ])}
            >
              <Ui.Text
                style={Style.Array([Ui.textCenter, Style.Object(dict{"fontSize": number(30.0)})])}
                emoji=true
              >
                {React.string(emoji)}
              </Ui.Text>
            </View>,
        },
        ~key=emoji,
        (),
      )
    })
    ->React.array}
    {React.jsx(
      EmojiPopup.\"EmojiPopup",
      {
        onEmojiSelected: emoji => {
          close()
          props.onEmojiSelect(emoji)
        },
        children: <View
          style={Style.Array([
            Ui.roundedFull,
            Style.Object(theme.atoms->DmEmojiUi.bgContrast50),
            size40(),
            Ui.justifyCenter,
            Ui.alignCenter,
          ])}
        >
          {React.jsx(
            SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("md"),
              "fill": JsValue.toUnknown(theme.palette->DmEmojiUi.contrast1000),
            },
          )}
        </View>,
      },
    )}
  </LayoutView>
}

let \"EmojiReactionPicker" = React.component(\"EmojiReactionPicker")
