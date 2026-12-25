module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module RenderChild = Bindings.ReactElements.RenderChild
type activeProps = {active: bool}

type props = {
  testID?: string,
  modui: Nullable.t<Profile.ui>,
  ignoreMute?: bool,
  style?: Style.t,
  activeStyle?: Style.t,
  childContainerStyle?: Style.t,
  children?: RenderChild.t<activeProps>,
}

type activeHiderProps = {
  testID: option<string>,
  modui: Profile.ui,
  style: Style.t,
  childContainerStyle: Style.t,
  children: React.element,
}

@get external rawStyle: props => Style.t = "style"
@get external rawActiveStyle: props => Style.t = "activeStyle"
@get external rawChildStyle: props => Style.t = "childContainerStyle"
@get external rawChild: props => RenderChild.t<activeProps> = "children"

let summarizeLabel = (
  causes: array<UseModerationCauseDescription.cause>,
  blur: option<UseModerationCauseDescription.cause>,
  desc: UseModerationCauseDescription.description,
  l,
  labelDefs,
  locale,
  globalLabelStrings,
) => {
  switch blur {
  | Some(blur) if JsValue.isTruthy(blur) =>
    if blur.kind != "label" || blur.source.kind != "user" {
      JsValue.isTruthy(desc.isSubjectAccount)
        ? Some(l(Lingui.msgTag`${Lingui.Text(desc.name)} (Account)`))
        : Some(desc.name)
    } else {
      let selfBlurCauses = []
      let hasAdultContentLabel = ref(false)
      for cause of causes {
        if cause.kind != "label" {
          continue
        }
        if cause.source.kind != "user" {
          continue
        }
        if (
          Moderation.\"ADULT_CONTENT_LABELS"->Array.some(value =>
            (value :> string) === cause.label.val
          )
        ) {
          if hasAdultContentLabel.contents {
            continue
          }
          hasAdultContentLabel := true
        }
        selfBlurCauses->Array.push(cause)->ignore
      }
      let selfBlurNames =
        selfBlurCauses
        ->Array.slice(~start=0, ~end=2)
        ->Array.map(cause =>
          if cause.kind != "label" {
            None
          } else {
            let def = switch cause.labelDef {
            | Nullable.Value(def) if JsValue.isTruthy(def) => def
            | _ => UseLabelInfo.getDefinition(labelDefs, cause.label)
            }
            Some(
              def.identifier == "porn" || def.identifier == "sexual"
                ? l(Lingui.msgTag`Adult Content`)
                : UseLabelInfo.getLabelStrings(locale, globalLabelStrings, def).name,
            )
          }
        )
      if Array.length(selfBlurNames) == 0 {
        Some(desc.name)
      } else {
        Some(
          selfBlurNames
          ->Set.fromArray
          ->Set.toArray
          ->Array.map(name => name->Option.getOr(""))
          ->Array.join(", "),
        )
      }
    }
  | _ => None
  }
}

let \"ContentHiderActive" = React.component((
  {testID, modui, style, childContainerStyle, children}: activeHiderProps,
) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {gtMobile} = ModerationDialogUi.useBreakpoints()
  let (override, setOverride) = BadgeUi.useBoolState(false)
  let control = ModerationDetailsDialog.useModerationDetailsDialogControl()
  let {labelDefs} = UseLabelInfo.useLabelDefinitions()
  let globalLabelStrings = UseGlobalLabelStrings.useGlobalLabelStrings()
  let {i18n} = Lingui.useLingui()
  let causes = Moderation.blurs(modui)
  let blur = Moderation.firstBlur(modui)
  let desc = UseModerationCauseDescription.useModerationCauseDescription(Nullable.fromOption(blur))
  let locale = UseLabelInfo.locale(i18n)
  let labelName = Bindings.ReactState.useMemo8(
    () => summarizeLabel(causes, blur, desc, l, labelDefs, locale, globalLabelStrings),
    (l, causes, blur, desc.name, desc.isSubjectAccount, labelDefs, locale, globalLabelStrings),
  )
  <Bindings.Reanimated.TestLayoutView
    testID
    layout={RescriptUi.nativeAnimation(Bindings.Reanimated.linearTransition)}
    style={Style.Array([RescriptUi.overflowHidden, style])}
  >
    <ModerationDetailsDialog control modcause=?blur />
    <ModerationDialogUi.RenderButton
      onPress={e => {
        BadgeUi.preventDefault(e)
        RescriptUi.stopPropagation(e)
        if !Profile.noOverride(modui) {
          setOverride(BadgeUi.Update(value => !value))
        } else {
          BadgeUi.openDialog(control)
        }
      }}
      label=desc.name
      accessibilityHint={Profile.noOverride(modui)
        ? l(Lingui.msgTag`Learn more about the moderation applied to this content`)
        : override
        ? l(Lingui.msgTag`Hides the content`)
        : l(Lingui.msgTag`Shows the content`)}
    >
      {state =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.wFull,
            RescriptUi.justifyStart,
            RescriptUi.alignCenter,
            RescriptUi.pyMd,
            RescriptUi.pxLg,
            RescriptUi.gapXs,
            RescriptUi.roundedSm,
            Style.Object(t.atoms.bg_contrast_25),
            gtMobile
              ? Style.Array([RescriptUi.gapSm, RescriptUi.pyLg, RescriptUi.mtXs, RescriptUi.pxXl])
              : Style.False,
            state.hovered || state.pressed
              ? Style.Object(RescriptUi.bgContrast50(t.atoms))
              : Style.False,
          ])}
        >
          {React.jsx(
            desc.icon,
            dict{
              "size": JsValue.toUnknown("md"),
              "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
              "style": JsValue.toUnknown({"marginLeft": -2}),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.flex1,
              ModerationDialogUi.textLeft,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              gtMobile ? Style.Array([RescriptUi.fontSemiBold]) : Style.False,
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.web(Style.Object(dict{"marginBottom": JsValue.toUnknown(1)})),
            ])}
            numberOfLines=2.0
          >
            {labelName->Option.map(React.string)->Option.getOr(Bindings.ReactElements.undefined)}
          </RescriptUi.Text>
          {!Profile.noOverride(modui)
            ? <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.fontSemiBold,
                  RescriptUi.leadingSnug,
                  gtMobile ? Style.Array([RescriptUi.fontSemiBold]) : Style.False,
                  Style.Object(t.atoms.text_contrast_high),
                  RescriptUi.web(Style.Object(dict{"marginBottom": JsValue.toUnknown(1)})),
                ])}
              >
                {override ? Lingui.trans(Lingui.msgTag`Hide`) : Lingui.trans(Lingui.msgTag`Show`)}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>}
    </ModerationDialogUi.RenderButton>
    {switch (desc.source, blur) {
    | (Some(source), Some(cause))
      if JsValue.isTruthy(source) && cause.kind == "label" && !override =>
      <ModerationDialogUi.RenderButton
        onPress={e => {
          BadgeUi.preventDefault(e)
          RescriptUi.stopPropagation(e)
          BadgeUi.openDialog(control)
        }}
        label={l(Lingui.msgTag`Learn more about the moderation applied to this content`)}
        style={Style.Array([RescriptUi.ptSm])}
      >
        {state =>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.textSm,
              RescriptUi.fontNormal,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
              ModerationDialogUi.textLeft,
            ])}
          >
            {desc.sourceType === Some("user")
              ? Lingui.trans(Lingui.msgTag`Labeled by the author.`)
              : Lingui.trans(
                  Lingui.msgTag`Labeled by ${Lingui.Text(
                    DisplayNames.sanitizeDisplayName(source, Nullable.undefined),
                  )}.`,
                )}
            {React.string(" ")}
            <RescriptUi.Text
              style={Style.Array([
                Style.Object(t.atoms.text_link),
                RescriptUi.textSm,
                state.hovered
                  ? Style.Array([
                      RescriptUi.web(
                        Style.Object(dict{"textDecoration": JsValue.toUnknown("underline")}),
                      ),
                    ])
                  : Style.False,
              ])}
            >
              {Lingui.trans(Lingui.msgTag`Learn more.`)}
            </RescriptUi.Text>
          </RescriptUi.Text>}
      </ModerationDialogUi.RenderButton>
    | _ => Bindings.ReactElements.falseNode
    }}
    {override
      ? <Bindings.Reanimated.EnteringChildrenView
          entering={RescriptUi.nativeAnimation(Bindings.Reanimated.fadeIn)}
          style=childContainerStyle
        >
          {children}
        </Bindings.Reanimated.EnteringChildrenView>
      : Bindings.ReactElements.falseNode}
  </Bindings.Reanimated.TestLayoutView>
})

let \"ContentHider" = React.component((props: props) => {
  let modui = Nullable.toOption(props.modui)
  let blur = modui->Option.flatMap(Moderation.firstBlur)
  let inactive =
    !JsValue.isTruthy(blur) ||
    (JsValue.isTruthy(props.ignoreMute) &&
    modui->Option.map(Moderation.isJustAMute)->Option.getOr(false))
  if inactive {
    <Bindings.NativeView.TestChildrenView testID=props.testID style={rawStyle(props)}>
      {RenderChild.render(rawChild(props), {active: false})}
    </Bindings.NativeView.TestChildrenView>
  } else {
    switch modui {
    | Some(modui) =>
      React.jsx(
        \"ContentHiderActive",
        {
          testID: props.testID,
          modui,
          style: Style.Array([rawStyle(props), rawActiveStyle(props)]),
          childContainerStyle: rawChildStyle(props),
          children: RenderChild.render(rawChild(props), {active: true}),
        },
      )
    | _ => React.null
    }
  }
})

let make = \"ContentHider"
