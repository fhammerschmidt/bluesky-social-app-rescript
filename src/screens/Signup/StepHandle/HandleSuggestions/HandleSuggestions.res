module Style = NativeStyle

type props = {
  suggestions: array<HandleAvailability.suggestion>,
  onSelect: HandleAvailability.suggestion => unit,
  sift: Sift.t,
}

module SuggestionRow = {
  @react.componentWithProps
  let make = (
    {active, isLast, props: {role, ariaSelected, onPress}, item}: Sift.row<
      HandleAvailability.suggestion,
    >,
  ) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    <Sift.Item
      role
      ariaSelected
      onPress
      ariaLabel={l(
        Lingui.msg({
          message: Lingui.macroTemplate`Select ${Lingui.Text(item.handle)}`,
          comment: "Accessibility label for a username suggestion in the account creation flow",
        }),
      )}
      style={interaction => Style.Array([
        RescriptUi.wFull,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.pMd,
        isLast ? Style.False : RescriptUi.borderB,
        Style.Object(theme.atoms.border_contrast_low),
        active || interaction.hovered || interaction.pressed
          ? Style.Object(theme.atoms.bg_contrast_25)
          : Style.False,
      ])}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
        {React.string(item.handle)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.positive700(theme.palette))}),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({
            message: "Available",
            comment: "Shown next to an available username suggestion in the account creation flow",
          }),
        )}
      </RescriptUi.Text>
    </Sift.Item>
  }
}

// The actual web Babel output uses native spread, retaining open SDK
// fields and enumerable symbols. Recover the known typed view only after
// copying all data properties and adding Sift's key.
external typedSuggestion: dict<unknown> => HandleAvailability.suggestion = "%identity"

let withKey = (suggestion: HandleAvailability.suggestion) => {
  let copy = dict{}
  JsObject.copyOwnEnumerableTo(copy, suggestion)
  JsObject.defineProperty(
    copy,
    JsObject.String("key"),
    {
      value: JsValue.toUnknown(suggestion.handle),
      enumerable: true,
      configurable: true,
      writable: true,
    },
  )->ignore
  typedSuggestion(copy)
}

@react.componentWithProps
let make = ({suggestions, onSelect, sift}: props) => {
  let theme = RescriptUi.useTheme()
  // Sift receives the original raw SDK suggestion fields plus its stable key.
  // The original React Compiler output memoizes keyed SDK copies independently
  // of theme and Sift positioning changes. Retain the same FlatList data identity.
  let data = React.useMemo1(() => suggestions->Array.map(withKey), [suggestions])
  <OnboardingRootUi.Portal>
    <Sift.Dropdown
      sift
      data
      onSelect
      outerStyle={Style.Array([
        RescriptUi.roundedSm,
        RescriptUi.wFull,
        RescriptUi.themeShadowSm(theme.atoms),
      ])}
      innerStyle={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.roundedSm,
        RescriptUi.border,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg),
        RescriptUi.wFull,
      ])}
      render={props => <SuggestionRow {...props} />}
    />
  </OnboardingRootUi.Portal>
}

let \"HandleSuggestions" = make
