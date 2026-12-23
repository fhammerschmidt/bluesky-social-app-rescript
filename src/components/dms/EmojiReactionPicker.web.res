module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = DmEmojiUi.reactionProps
type emoji = {@as("native") native_: string}

module Root = {
  type props = {onEmojiSelect: emoji => unit, children: React.element}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {label: string, children: DmEmojiUi.triggerChild => React.element}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Trigger"
}

module Picker = {
  type props = {keepOpenWhenShiftHeld: bool}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Picker"
}

type webEvent
type documentElement
@val @scope("document") external activeElement: Nullable.t<documentElement> = "activeElement"
@val @scope("document") external documentBody: Nullable.t<documentElement> = "body"
@send external preventDefault: webEvent => unit = "preventDefault"
type menuContext = {control: BadgeUi.dialogControl}
@module("#/components/Menu") external useMenuContext: unit => menuContext = "useMenuContext"
@get external isOpen: BadgeUi.dialogControl => bool = "isOpen"

module Outer = {
  type props = {style: Style.t, onCloseAutoFocus: webEvent => unit, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module Item = {
  type props = {className: string, onSelect: unit => unit, style: Style.t, children: React.element}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Item"
}

module PickerButtonItem = {
  type props = {asChild: bool, className: string, children: React.element}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Item"
}

module Pressable = {
  type props = {
    accessibilityRole: [#button],
    role: [#button],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

@module("#/alf") external flatten: Style.t => Style.t = "flatten"
let number = n => JsValue.toUnknown(n)
let size34 = () => Style.Object(dict{"width": number(34.0), "height": number(34.0)})
type menuProps = {message: DmLexicon.message, onEmojiSelect: string => unit}

let \"MenuInner" = (props: menuProps) => {
  let t = Ui.useTheme()
  let {control} = useMenuContext()
  let {currentAccount} = DmEmojiUi.useSession()
  let did = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let (expanded, setExpanded) = BadgeUi.useBoolState(false)
  let (prevOpen, setPrevOpen) = BadgeUi.useBoolState(control->isOpen)
  if control->isOpen != prevOpen {
    setPrevOpen(Value(control->isOpen))
    if !(control->isOpen) {
      setExpanded(Value(false))
    }
  }
  let handleEmojiSelect = emoji => {
    control->BadgeUi.close
    props.onEmojiSelect(emoji)
  }
  let limitReacted = Util.hasReachedReactionLimit(props.message, did)
  expanded
    ? <Picker keepOpenWhenShiftHeld=false />
    : <Outer
        style={Style.Array([Ui.roundedFull])}
        onCloseAutoFocus={event => {
          if activeElement->JsValue.isTruthy && activeElement !== documentBody {
            event->preventDefault
          }
        }}
      >
        <View style={Style.Array([Ui.flexRow, Ui.gapXs])}>
          {DmEmojiUi.emojis
          ->Array.map(emoji => {
            let alreadyReacted = Util.hasAlreadyReacted(props.message, did, emoji)
            let className =
              "EmojiReactionPicker__Pressable" ++
              (alreadyReacted ? " __selected" : "") ++ (limitReacted ? " __disabled" : "")
            React.jsxKeyed(
              Item.make,
              {
                className,
                onSelect: () => handleEmojiSelect(emoji),
                style: flatten(
                  Style.Array([
                    DmEmojiUi.flex,
                    Ui.flexCol,
                    Ui.roundedFull,
                    Ui.justifyCenter,
                    Ui.alignCenter,
                    Ui.transitionTransform,
                    size34(),
                    alreadyReacted
                      ? Style.Object(
                          dict{
                            "backgroundColor": JsValue.toUnknown(
                              t.atoms.bg_contrast_100->Ui.backgroundColor,
                            ),
                          },
                        )
                      : Style.False,
                  ]),
                ),
                children: <Ui.Text
                  style={Style.Array([Ui.textCenter, Style.Object(dict{"fontSize": number(28.0)})])}
                  emoji=true
                >
                  {React.string(emoji)}
                </Ui.Text>,
              },
              ~key=emoji,
              (),
            )
          })
          ->React.array}
          <PickerButtonItem asChild=true className="EmojiReactionPicker__PickerButton">
            <Pressable
              accessibilityRole=#button
              role=#button
              onPress={() => setExpanded(Value(true))}
              style={flatten(
                Style.Array([
                  Ui.roundedFull,
                  Style.Object(dict{"height": number(34.0), "width": number(34.0)}),
                  Style.Object(t.atoms->DmEmojiUi.bgContrast50),
                  Ui.justifyCenter,
                  Ui.alignCenter,
                ]),
              )}
            >
              {React.jsx(
                SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("md"),
                  "style": JsValue.toUnknown(t.atoms.text_contrast_medium),
                },
              )}
            </Pressable>
          </PickerButtonItem>
        </View>
      </Outer>
}

let \"MenuInner" = React.component(\"MenuInner")

let \"EmojiReactionPicker" = (props: props) => {
  let children = switch props.children {
  | Some(children) if JsValue.isTruthy(children) => children
  | _ => JsError.throwWithMessage("EmojiReactionPicker requires the children prop on web")
  }
  let l = Lingui.useLingui().translate
  <Root onEmojiSelect={emoji => props.onEmojiSelect(emoji.native_)}>
    <Trigger label={l(Lingui.msg({message: "Add emoji reaction"}))}>{children}</Trigger>
    {React.jsx(\"MenuInner", {message: props.message, onEmojiSelect: props.onEmojiSelect})}
  </Root>
}

let \"EmojiReactionPicker" = React.component(\"EmojiReactionPicker")
