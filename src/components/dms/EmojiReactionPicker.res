module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = DmEmojiUi.reactionProps
type measurement = {x: Nullable.t<float>, y: Nullable.t<float>, width: Nullable.t<float>}
type context = {measurement: Nullable.t<measurement>, close: unit => unit}
type menuContext = {align: [#left | #right], xOffset: float}

@module("#/components/ContextMenu/context")
external useContextMenu: unit => context = "useContextMenuContext"

@module("#/components/ContextMenu/context")
external useMenuContext: unit => menuContext = "useContextMenuMenuContext"

type layout = {width: float, height: float}
type layoutNativeEvent = {layout: layout}
type layoutEvent = {nativeEvent: layoutNativeEvent}
@module("react") external useLayoutState: layout => (layout, layout => unit) = "useState"
type spaces = {xs: float}
type tokens = {space: spaces}
@module("#/alf") external tokens: tokens = "tokens"
type position = {x: float, y: float, height: float, width: float}

module LayoutView = {
  type props = {onLayout: layoutEvent => unit, style: Style.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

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
  ->Nullable.toOption
  ->Option.flatMap(value => get(value)->Nullable.toOption)
  ->Option.getOr(0.0)

let \"EmojiReactionPicker" = (props: props) => {
  let l = Lingui.useLingui().translate
  let {currentAccount} = DmEmojiUi.useSession()
  let t = Ui.useTheme()
  let message = props.message
  let did = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let isFromSelf = message.sender->Nullable.toOption->Option.map(sender => sender.did) === did
  let {measurement, close} = useContextMenu()
  let {align, xOffset} = useMenuContext()
  let (layout, setLayout) = useLayoutState({width: 0.0, height: 0.0})
  let {width: screenWidth} = Bindings.NativeDimensions.useWindowDimensions()
  let position = React.useMemo5(() => {
    x: align == #left
      ? measured(measurement, m => m.x) +. xOffset
      : measured(measurement, m => m.x) +. measured(measurement, m => m.width) -. layout.width,
    y: measured(measurement, m => m.y) -. tokens.space.xs -. layout.height,
    height: layout.height,
    width: layout.width,
  }, (measurement, align, xOffset, screenWidth, layout))
  let limitReacted = Util.hasReachedReactionLimit(message, did)
  let bgColor = t.scheme == #light ? t.atoms.bg : t.atoms.bg_contrast_25
  <LayoutView
    onLayout={evt => setLayout(evt.nativeEvent.layout)}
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
      Style.Object(t.atoms.border_contrast_low),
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
                      alreadyReacted ? t.palette->DmEmojiUi.negative100 : t.palette.primary_500,
                    )
                  : alreadyReacted
                  ? background(t.palette->DmEmojiUi.primary200)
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
            Style.Object(t.atoms->DmEmojiUi.bgContrast50),
            size40(),
            Ui.justifyCenter,
            Ui.alignCenter,
          ])}
        >
          {React.jsx(
            SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("md"),
              "fill": JsValue.toUnknown(t.palette->DmEmojiUi.contrast1000),
            },
          )}
        </View>,
      },
    )}
  </LayoutView>
}

let \"EmojiReactionPicker" = React.component(\"EmojiReactionPicker")
