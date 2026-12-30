module Style = NativeStyle

type props = Sift.row<AutocompleteItemTypes.t>
let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.componentWithProps
let make = ({active, props: controls, item}: props) => {
  let theme = Alf.useTheme(None)
  switch item {
  | AutocompleteItemTypes.Emoji({value, emoji}) =>
    <Sift.Item
      role=controls.role
      ariaSelected=controls.ariaSelected
      onPress=controls.onPress
      style={state => Style.Array([
        Style.Object(
          dict{"paddingVertical": JsValue.toUnknown(6), "paddingHorizontal": JsValue.toUnknown(10)},
        ),
        atom("flex_row"),
        atom("align_center"),
        atom("gap_sm"),
        Style.Array(
          active || state.hovered || state.pressed
            ? [Style.Object(theme.atoms.bg_contrast_25)]
            : [],
        ),
      ])}
    >
      <Typography style={Style.Array([atom("text_xl"), atom("leading_tight")])}>
        {React.string(value)}
      </Typography>
      <Typography style={Style.Array([atom("text_md"), atom("leading_tight")])}>
        {React.string(":")}
        {React.string(EmojiMart.id(emoji))}
        {React.string(":")}
      </Typography>
    </Sift.Item>
  | _ => React.null
  }
}

let \"AutocompleteItemEmoji" = make
