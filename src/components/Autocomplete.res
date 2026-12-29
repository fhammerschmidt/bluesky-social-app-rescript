module Style = NativeStyle

type item = AutocompleteItemTypes.t
type row = Sift.row<item>

type props = {
  inverted?: bool,
  sift: Sift.t,
  data: array<item>,
  render?: row => React.element,
  onSelect: item => unit,
  onDismiss: unit => unit,
  fullWidth?: bool,
}

let atom = name => Alf.atoms->Dict.getUnsafe(name)

let renderItem = (row: row) =>
  switch row.item {
  | AutocompleteItemTypes.Profile(_) => React.jsx(AutocompleteItemProfile.make, row)
  | Emoji(_) => React.jsx(AutocompleteItemEmoji.make, row)
  | Search(_) => React.jsx(AutocompleteItemSearch.make, row)
  | Topic(_) => React.jsx(AutocompleteItemTopic.make, row)
  | Tag(_) => <></>
  }

@react.componentWithProps
let make = ({?inverted, sift, data, ?render, onSelect, onDismiss, ?fullWidth}: props) => {
  let theme = Alf.useTheme(None)
  let updatePosition = React.useCallback1(_ => Sift.updatePosition(sift)->ignore, [sift])
  UseOnKeyboard.useOnKeyboard(#keyboardDidShow, updatePosition)
  UseOnKeyboard.useOnKeyboard(#keyboardDidHide, updatePosition)
  let width = Style.Object(
    AppEnv.isWeb && !(fullWidth->Option.getOr(false))
      ? dict{"maxWidth": JsValue.toUnknown(300)}
      : dict{},
  )
  <Portal>
    <Sift.Dropdown
      inverted=?inverted
      sift
      data
      onSelect
      onDismiss
      outerStyle={Style.Array([
        atom("rounded_md"),
        atom("w_full"),
        Style.Object(theme.atoms.shadow_lg),
        width,
      ])}
      innerStyle={Style.Array([
        atom("overflow_hidden"),
        atom("rounded_md"),
        atom("border"),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg),
        atom("w_full"),
        width,
      ])}
      render={render->Option.getOr(renderItem)}
    />
  </Portal>
}

let \"Autocomplete" = make
let \"AutocompleteItemEmoji" = AutocompleteItemEmoji.make
let \"AutocompleteItemProfile" = AutocompleteItemProfile.make
let useAutocomplete = AutocompleteQuery.useAutocomplete
let parseAutocompleteItemType = AutocompleteUtil.parseAutocompleteItemType
