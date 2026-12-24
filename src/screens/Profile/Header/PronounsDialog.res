module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

@module("#/lib/constants") external maxPronouns: int = "MAX_PRONOUNS"

// Only reveal the count when someone nears the limit.
let showCountFrom = 12

let \"PRONOUN_SUGGESTIONS" = [
  Lingui.msg({
    message: "she/her",
    comment: "Suggested pronouns in Edit Profile. Keep the “subject/object” shape if your language has one: picking several suggestions combines the part before the slash, e.g. “she/they”.",
  }),
  Lingui.msg({
    message: "he/him",
    comment: "Suggested pronouns in Edit Profile. Keep the “subject/object” shape if your language has one: picking several suggestions combines the part before the slash, e.g. “he/they”.",
  }),
  Lingui.msg({
    message: "they/them",
    comment: "Suggested pronouns in Edit Profile. Keep the “subject/object” shape if your language has one: picking several suggestions combines the part before the slash, e.g. “they/she”.",
  }),
]

// Retain the named ICU placeholders from the original macros.
let counterLabel = (l, length, \"MAX_PRONOUNS") =>
  l(Lingui.msgTag`${Lingui.Number(length)} out of ${Lingui.Number(\"MAX_PRONOUNS")} characters`)

let limitWarning = \"MAX_PRONOUNS" =>
  Lingui.trans(
    Lingui.msg({
      message: Lingui.pluralOtherText(
        \"MAX_PRONOUNS",
        {other: "Pronouns can be up to # characters."},
      ),
    }),
  )

// Draw the check at 10pt, centered within the usual icon dimensions.
let smallCheckIcon = React.component((props: Bindings.NativeSvg.props) => {
  let width = props->Dict.getUnsafe("width")->Bindings.JsValue.toNumberValue
  let rest = dict{...props}
  rest->Dict.delete("width")
  rest->Dict.set("width", Bindings.JsValue.toUnknown(10))
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.alignCenter,
      RescriptUi.justifyCenter,
      Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(width),
          "height": Bindings.JsValue.toUnknown(width),
        },
      ),
    ])}
  >
    {React.jsx(SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded", rest)}
  </Bindings.NativeView>
})

type innerProps = {pronouns: string, onSave: string => unit}

let inner = React.component(({pronouns: initialPronouns, onSave}: innerProps) => {
  let control = AfterReportUi.useDialogContext()
  let {translate: l, i18n} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let (pronouns, setPronouns) = Bindings.ReactState.useStringState(initialPronouns)
  let isEditing = initialPronouns != ""
  let length = Bindings.Grapheme.count(pronouns)
  let tooLong = length > maxPronouns
  let suggestions = \"PRONOUN_SUGGESTIONS"->Array.map(s => i18n->Lingui.translate(s))
  let picked =
    PronounSuggestions.parsePronouns(pronouns, suggestions)->Null.toOption->Option.getOr([])
  let save = next =>
    if !tooLong {
      control->BadgeUi.closeThen(() => onSave(next->String.trim))
    }
  let closeInset = RescriptUi.isLiquidGlass ? RescriptUi.space2xl : RescriptUi.spaceXl
  <BadgeUi.DialogScrollableInner
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(480)}))}
    label={isEditing ? l(Lingui.msgTag`Edit pronouns`) : l(Lingui.msgTag`Add pronouns`)}
  >
    <BadgeUi.RoundCloseButton
      label={l(Lingui.msgTag`Close`)}
      size=#small
      shape=#round
      color=#secondary
      onPress={() => control->BadgeUi.close}
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.z10,
        Style.Object(
          dict{
            "top": Bindings.JsValue.toUnknown(closeInset),
            "right": Bindings.JsValue.toUnknown(closeInset),
          },
        ),
      ])}
    >
      <BadgeUi.SizedButtonIcon icon={SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded"} />
    </BadgeUi.RoundCloseButton>
    <Bindings.NativeView style={Style.Array([RescriptUi.gap2xl, RescriptUi.mtSm])}>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2xl,
            RescriptUi.fontBold,
            RescriptUi.leadingTight,
            Style.Object(dict{"paddingRight": Bindings.JsValue.toUnknown(48)}),
          ])}
        >
          {isEditing
            ? Lingui.trans(Lingui.msgTag`Edit pronouns`)
            : Lingui.trans(Lingui.msgTag`Add pronouns`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Your pronouns show next to your handle on your profile.`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
        <Bindings.NativeView.AriaGroup
          role=#group
          label={l(Lingui.msgTag`Pronouns`)}
          style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.gapSm])}
        >
          {suggestions
          ->Array.mapWithIndex((value, index) => {
            let selected = picked->Array.includes(index)
            <BadgeUi.CheckboxPill
              key=value
              role=#checkbox
              checked=selected
              label=value
              size=#small
              color={selected ? #secondary_inverted : #secondary}
              style={selected
                ? Some(Style.Object(dict{"paddingLeft": Bindings.JsValue.toUnknown(12)}))
                : None}
              onPress={() =>
                setPronouns(PronounSuggestions.togglePronoun(pronouns, index, suggestions))}
              testID={"profilePronouns-" ++ Int.toString(index)}
            >
              {selected
                ? <BadgeUi.SizedButtonIcon icon=smallCheckIcon size=#xs />
                : Bindings.ReactElements.falseNode}
              <BadgeUi.StyledButtonText
                style={Style.Array([!selected ? Style.Object(theme.atoms.text) : Style.False])}
              >
                {React.string(value)}
              </BadgeUi.StyledButtonText>
            </BadgeUi.CheckboxPill>
          })
          ->React.array}
        </Bindings.NativeView.AriaGroup>
        <Bindings.NativeView>
          <TextFieldUi.Root isInvalid=tooLong>
            <TextFieldUi.DialogInput
              testID="editProfilePronounsInput"
              label={l(Lingui.msgTag`Pronouns`)}
              placeholder={l(
                Lingui.msg({
                  message: "e.g. they/them",
                  comment: "Example pronouns in the pronouns field",
                }),
              )}
              value=pronouns
              onChangeText=setPronouns
              autoCapitalize=#none
              autoCorrect=false
              returnKeyType=#done
              onSubmitEditing={() => save(pronouns)}
            />
            {length >= showCountFrom
              ? <TextFieldUi.SuffixText
                  label={counterLabel(l, length->Int.toFloat, maxPronouns->Int.toFloat)}
                  style={Style.Array([
                    RescriptUi.textSm,
                    tooLong
                      ? Style.Object(
                          dict{
                            "color": Bindings.JsValue.toUnknown(
                              theme.palette->RescriptUi.negative400,
                            ),
                          },
                        )
                      : Style.Object(theme.atoms->RescriptUi.textContrastLow),
                    Style.Object(dict{"paddingRight": Bindings.JsValue.toUnknown(0)}),
                  ])}
                >
                  {React.int(length)}
                  {React.string("/")}
                  {React.int(maxPronouns)}
                </TextFieldUi.SuffixText>
              : Bindings.ReactElements.falseNode}
          </TextFieldUi.Root>
          {tooLong
            ? <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.mtXs,
                  RescriptUi.fontSemiBold,
                  Style.Object(
                    dict{
                      "color": Bindings.JsValue.toUnknown(theme.palette->RescriptUi.negative400),
                    },
                  ),
                ])}
              >
                {limitWarning(maxPronouns->Int.toFloat)}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <BadgeUi.SaveButton
          testID="editProfilePronounsDoneBtn"
          label={l(Lingui.msgTag`Done`)}
          onPress={() => save(pronouns)}
          disabled=tooLong
          size=#large
          color=#primary
          style={Style.Array([
            tooLong ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}) : Style.False,
          ])}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Done`)}</BadgeUi.ButtonText>
        </BadgeUi.SaveButton>
        {isEditing
          ? <BadgeUi.DialogButton
              testID="editProfilePronounsRemoveBtn"
              label={l(Lingui.msgTag`Remove pronouns`)}
              onPress={() => control->BadgeUi.closeThen(() => onSave(""))}
              size=#large
              color=#secondary
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Remove pronouns`)}
              </BadgeUi.ButtonText>
            </BadgeUi.DialogButton>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Bindings.NativeView>
  </BadgeUi.DialogScrollableInner>
})

type props = {control: BadgeUi.dialogControl, pronouns: string, onSave: string => unit}

let make = React.component(({control, pronouns, onSave}: props) =>
  <BadgeUi.DialogAlignedOuter
    control webOptions={{alignCenter: true}} nativeOptions={{preventExpansion: true}}
  >
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {React.jsx(inner, {pronouns, onSave})}
  </BadgeUi.DialogAlignedOuter>
)

let \"PronounsDialog" = make
