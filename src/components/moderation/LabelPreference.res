module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui

type preference = UseLabelBehaviorDescription.preference
type childProps = {children?: React.element}
type contentProps = {children?: React.element, name: string, description: string}

type buttonsProps = {
  name: string,
  values: array<string>,
  onChange: array<string> => unit,
  ignoreLabel?: string,
  warnLabel?: string,
  hideLabel?: string,
  disabled?: bool,
}

type globalProps = {labelDefinition: UseLabelInfo.definition, disabled?: bool}
type labelerProps = {labelDefinition: UseLabelInfo.definition, disabled?: bool, labelerDid?: string}

module ToggleGroup = {
  type props = {
    disabled: option<bool>,
    label: string,
    values: array<string>,
    onChange: array<string> => unit,
    children: React.element,
  }

  @module("#/components/forms/ToggleButton") external make: React.component<props> = "Group"
}

module ToggleButton = {
  type props = {name: preference, label: string, children: React.element}
  @module("#/components/forms/ToggleButton") external make: React.component<props> = "Button"
}

module ToggleText = {
  type props = {children: React.element}
  @module("#/components/forms/ToggleButton") external make: React.component<props> = "ButtonText"
}

type labels = dict<Nullable.t<preference>>
type labelerPreferences = {did: string, labels: labels}

type moderationPrefs = {
  labels: labels,
  labelers: array<labelerPreferences>,
  adultContentEnabled: bool,
}

type preferences = {moderationPrefs: moderationPrefs}
type preferenceQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferenceQuery = "usePreferencesQuery"

type mutationInput = {label: string, visibility: option<string>, labelerDid: option<string>}
type variables = {visibility: Nullable.t<preference>}
type mutation = {mutate: mutationInput => unit, variables: Nullable.t<variables>}

@module("#/state/queries/preferences")
external usePreferencesSetContentLabelMutation: unit => mutation =
  "usePreferencesSetContentLabelMutation"

@get_index external labelAt: (labels, string) => Nullable.t<preference> = ""
@get_index external firstValue: (array<string>, int) => option<string> = ""

@get_index
external globalStringsAt: (
  UseGlobalLabelStrings.globalLabelStrings,
  string,
) => UseGlobalLabelStrings.strings = ""

@get external defaultSetting: UseLabelInfo.definition => Nullable.t<preference> = "defaultSetting"
@get external flags: UseLabelInfo.definition => array<string> = "flags"

let prefFor = (preferences, identifier) =>
  preferences->Option.flatMap(prefs =>
    labelAt(prefs.moderationPrefs.labels, identifier)->Nullable.toOption
  )

let optimistic = variables =>
  variables->Nullable.toOption->Option.flatMap(variables => Nullable.toOption(variables.visibility))

module Outer = {
  let make = React.component((props: childProps) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.gapSm,
        RescriptUi.pxLg,
        RescriptUi.pyLg,
        RescriptUi.justifyBetween,
        RescriptUi.flexWrap,
      ])}
    >
      {props.children->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativeView>
  )
}

let \"Outer" = Outer.make

module Content = {
  let make = React.component(({name, description, ?children}: contentProps) => {
    let t = RescriptUi.useTheme()
    let {gtPhone} = ModerationDialogUi.useBreakpoints()
    <Bindings.NativeView style={Style.Array([RescriptUi.gapXs, RescriptUi.flex1])}>
      <RescriptUi.Text
        emoji=true
        style={Style.Array([
          RescriptUi.fontSemiBold,
          gtPhone ? RescriptUi.textSm : RescriptUi.textMd,
        ])}
      >
        {React.string(name)}
      </RescriptUi.Text>
      <RescriptUi.Text
        emoji=true
        style={Style.Array([Style.Object(t.atoms.text_contrast_medium), RescriptUi.leadingSnug])}
      >
        {React.string(description)}
      </RescriptUi.Text>
      {children->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativeView>
  })
}

let \"Content" = Content.make

let renderButton = (name, label) =>
  switch label {
  | Some(label) if JsValue.isTruthy(label) =>
    <ToggleButton name label>
      <ToggleText>{React.string(label)}</ToggleText>
    </ToggleButton>
  | Some(value) => React.string(value)
  | None => Bindings.ReactElements.undefined
  }

module Buttons = {
  let make = React.component((
    {name, values, onChange, ?ignoreLabel, ?warnLabel, ?hideLabel, ?disabled}: buttonsProps,
  ) => {
    let {translate: l} = Lingui.useLingui()
    <Bindings.NativeView
      style={Style.Array([
        Style.Object(dict{"minHeight": JsValue.toUnknown(35)}),
        RescriptUi.wFull,
      ])}
    >
      <ToggleGroup
        disabled
        label={l(
          Lingui.msgTag`Configure content filtering setting for category: ${Lingui.Text(name)}`,
        )}
        values
        onChange
      >
        {renderButton(#ignore, ignoreLabel)}
        {renderButton(#warn, warnLabel)}
        {renderButton(#hide, hideLabel)}
      </ToggleGroup>
    </Bindings.NativeView>
  })
}

let \"Buttons" = Buttons.make

let \"GlobalLabelPreference" = React.component(({labelDefinition, ?disabled}: globalProps) => {
  let {translate: l} = Lingui.useLingui()
  let identifier = labelDefinition.identifier
  let preferences = usePreferencesQuery().data->Nullable.toOption
  let {mutate, variables} = usePreferencesSetContentLabelMutation()
  let savedPref = prefFor(preferences, identifier)
  let pref = optimistic(variables)->Option.orElse(savedPref)->Option.getOr(#warn)
  let allLabelStrings = UseGlobalLabelStrings.useGlobalLabelStrings()
  let labelStrings = if Bindings.JsObject.hasProperty(allLabelStrings, identifier) {
    globalStringsAt(allLabelStrings, identifier)
  } else {
    {name: identifier, description: `Labeled "${identifier}"`}
  }
  let hide = l(Lingui.msgTag`Hide`)
  let warn = l(Lingui.msgTag`Warn`)
  let ignore = l(Lingui.msgTag`Show`)
  <Outer>
    <Content name={labelStrings.name} description={labelStrings.description} />
    <Buttons
      name={String.toLowerCase(labelStrings.name)}
      values={[pref :> string]}
      onChange={values =>
        mutate({label: identifier, visibility: firstValue(values, 0), labelerDid: None})}
      ignoreLabel=ignore
      warnLabel=warn
      hideLabel=hide
      disabled=?disabled
    />
  </Outer>
})

let \"LabelerLabelPreference" = React.component((
  {labelDefinition, ?disabled, ?labelerDid}: labelerProps,
) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {gtPhone} = ModerationDialogUi.useBreakpoints()
  let isGlobalLabel = !JsValue.isTruthy(labelDefinition.definedBy)
  let identifier = labelDefinition.identifier
  let preferences = usePreferencesQuery().data->Nullable.toOption
  let {mutate, variables} = usePreferencesSetContentLabelMutation()
  let savedPref = switch labelerDid {
  | Some(did) if JsValue.isTruthy(did) && !isGlobalLabel =>
    preferences
    ->Option.flatMap(prefs =>
      prefs.moderationPrefs.labelers->Array.find(labeler => labeler.did == did)
    )
    ->Option.flatMap(labeler => labelAt(labeler.labels, identifier)->Nullable.toOption)
  | _ => prefFor(preferences, identifier)
  }
  let pref = switch optimistic(variables)->Option.orElse(savedPref) {
  | Some(pref) => pref
  | None => defaultSetting(labelDefinition)->Nullable.toOption->Option.getOr(#warn)
  }
  let canWarn = !(labelDefinition.blurs == "none" && labelDefinition.severity == "none")
  let adultOnly = flags(labelDefinition)->Array.includes("adult")
  let adultDisabled =
    adultOnly &&
    !JsValue.isTruthy(preferences->Option.map(prefs => prefs.moderationPrefs.adultContentEnabled))
  let cantConfigure = isGlobalLabel || adultDisabled
  let showConfig = !JsValue.isTruthy(disabled) && (gtPhone || !cantConfigure)
  let prefAdjusted = adultDisabled ? #hide : !canWarn && pref === #warn ? #ignore : pref
  let currentPrefLabel = UseLabelBehaviorDescription.useLabelBehaviorDescription(
    labelDefinition,
    prefAdjusted,
  )
  let hideLabel = UseLabelBehaviorDescription.useLabelBehaviorDescription(labelDefinition, #hide)
  let warnLabel = UseLabelBehaviorDescription.useLabelBehaviorDescription(labelDefinition, #warn)
  let ignoreLabel = UseLabelBehaviorDescription.useLabelBehaviorDescription(
    labelDefinition,
    #ignore,
  )
  let globalLabelStrings = UseGlobalLabelStrings.useGlobalLabelStrings()
  let labelStrings = UseLabelInfo.getLabelStrings(
    UseLabelInfo.locale(i18n),
    globalLabelStrings,
    labelDefinition,
  )
  <Outer>
    <Content name={labelStrings.name} description={labelStrings.description}>
      {cantConfigure
        ? <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.gapXs,
              RescriptUi.alignCenter,
              RescriptUi.mtXs,
            ])}
          >
            {React.jsx(
              SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
              dict{
                "size": JsValue.toUnknown("sm"),
                "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_high)),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([
                Style.Object(t.atoms.text_contrast_medium),
                RescriptUi.fontSemiBold,
                RescriptUi.italic,
              ])}
            >
              {adultDisabled
                ? Lingui.trans(Lingui.msgTag`Adult content is disabled.`)
                : isGlobalLabel
                ? Lingui.transWithComponents(
                  Lingui.msg({message: "Configured in <0>moderation settings</0>."}),
                  dict{
                    "0": <ModerationDialogUi.InlineLinkText
                      label={l(Lingui.msgTag`moderation settings`)}
                      to="/moderation"
                      style=RescriptUi.textSm
                    >
                      {React.null}
                    </ModerationDialogUi.InlineLinkText>,
                  },
                )
                : React.null}
            </RescriptUi.Text>
          </Bindings.NativeView>
        : Bindings.ReactElements.falseNode}
    </Content>
    {showConfig
      ? <>
          {cantConfigure
            ? <Bindings.NativeView
                style={Style.Array([
                  Style.Object(dict{"minHeight": JsValue.toUnknown(35)}),
                  RescriptUi.pxMd,
                  RescriptUi.pyMd,
                  RescriptUi.roundedSm,
                  RescriptUi.border,
                  Style.Object(t.atoms.border_contrast_low),
                  RescriptUi.selfStart,
                ])}
              >
                <RescriptUi.Text
                  emoji=true
                  style={Style.Array([
                    RescriptUi.fontSemiBold,
                    Style.Object(RescriptUi.textContrastLow(t.atoms)),
                  ])}
                >
                  {React.string(currentPrefLabel)}
                </RescriptUi.Text>
              </Bindings.NativeView>
            : <Buttons
                name={String.toLowerCase(labelStrings.name)}
                values={[pref :> string]}
                onChange={values =>
                  mutate({label: identifier, visibility: firstValue(values, 0), labelerDid})}
                ignoreLabel
                warnLabel=?{canWarn ? Some(warnLabel) : None}
                hideLabel
              />}
        </>
      : Bindings.ReactElements.falseNode}
  </Outer>
})
