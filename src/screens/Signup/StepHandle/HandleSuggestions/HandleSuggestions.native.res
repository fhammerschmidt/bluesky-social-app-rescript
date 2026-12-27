module Style = NativeStyle

type props = {
  suggestions: array<HandleAvailability.suggestion>,
  onSelect: HandleAvailability.suggestion => unit,
  sift: Sift.t,
}

module SuggestionButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    hoverStyle: Style.t,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@react.componentWithProps
let make = ({suggestions, onSelect}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  <Reanimated.View
    entering=?{SignupInfoUi.native(
      Reanimated.easeBuilder(Reanimated.fadeInDown, Reanimated.out(Reanimated.exp)),
    )}
    exiting=?{SignupInfoUi.native(Reanimated.fadeOut)}
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.border,
      RescriptUi.roundedSm,
      RescriptUi.themeShadowSm(theme.atoms),
      Style.Object(theme.atoms.bg),
      Style.Object(theme.atoms.border_contrast_low),
      RescriptUi.mtXs,
      RescriptUi.z50,
      RescriptUi.wFull,
      RescriptUi.zoomFadeIn,
    ])}
  >
    {suggestions
    ->Array.mapWithIndex((suggestion, index) =>
      <SuggestionButton
        label={l(
          Lingui.msg({
            message: Lingui.macroTemplate`Select ${Lingui.Text(suggestion.handle)}`,
            comment: "Accessibility label for a username suggestion in the account creation flow",
          }),
        )}
        key=suggestion.handle
        onPress={() => onSelect(suggestion)}
        hoverStyle={Style.Array([Style.Object(theme.atoms.bg_contrast_25)])}
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          RescriptUi.pMd,
          RescriptUi.borderB,
          Style.Object(theme.atoms.border_contrast_low),
          index === 0
            ? Style.Object(
                dict{
                  "borderTopStartRadius": JsValue.toUnknown(RescriptUi.borderRadiusSm),
                  "borderTopEndRadius": JsValue.toUnknown(RescriptUi.borderRadiusSm),
                },
              )
            : Style.False,
          index === Array.length(suggestions) - 1
            ? Style.Array([
                Style.Object(
                  dict{
                    "borderBottomStartRadius": JsValue.toUnknown(RescriptUi.borderRadiusSm),
                    "borderBottomEndRadius": JsValue.toUnknown(RescriptUi.borderRadiusSm),
                  },
                ),
                RescriptUi.borderB0,
              ])
            : Style.False,
        ])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
          {React.string(suggestion.handle)}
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
      </SuggestionButton>
    )
    ->React.array}
  </Reanimated.View>
}

let \"HandleSuggestions" = make
