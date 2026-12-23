module U = ComposerSettingsUi
module Ui = RescriptUi
module View = Bindings.NativeView
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
type label = Moderation.selfLabel
type props = {labels: array<label>, lockedLabels?: array<label>, onChange: array<label> => unit}

let updateLabels = (labels, category, newLabels) => {
  let newLabel = newLabels[newLabels->Array.length - 1]
  let filtered = labels->Array.filter(label => !(category->Array.includes(label)))
  let filtered = filtered->Array.filter(V.isTruthy)
  let next = switch newLabel {
  | Some(label) if V.isTruthy(label) => [...filtered, label]
  | _ => filtered
  }
  next->Set.fromArray->Set.toArray
}

module ToggleGroup = {
  type props = {
    label: string,
    values: array<label>,
    disabled: bool,
    onChange: array<label> => unit,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module PanelGroup = {
  type props = {children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "PanelGroup"
}

module ToggleItem = {
  type selected = {selected: bool}
  type props = {name: label, label: string, hitSlop: float, children: selected => React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Panel = {
  type props = {active: bool, adjacent?: [#trailing | #both | #leading], children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Panel"
}

module PanelText = {
  type props = {children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "PanelText"
}

@module("#/components/forms/Toggle") external checkbox: React.component<dict<unknown>> = "Checkbox"

module LabelDescriptionText = {
  @react.component
  let make = (~children) => {
    let t = Ui.useTheme()
    <Ui.Text style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}>
      {children}
    </Ui.Text>
  }
}

let item = (name, label, body, adjacent) =>
  <ToggleItem name label hitSlop=0.>
    {({selected}) =>
      <Panel active=selected ?adjacent>
        {React.jsx(checkbox, dict{})}
        <PanelText>{body}</PanelText>
      </Panel>}
  </ToggleItem>

module Inner = {
  @react.component
  let make = (~labels, ~lockedLabels, ~updateAdultLabels, ~updateOtherLabels) => {
    let l = Lingui.useLingui().translate
    let control = U.useDialogContext()
    let t = Ui.useTheme()
    let adultLocked =
      lockedLabels->Array.some(label => Moderation.\"ADULT_CONTENT_LABELS"->Array.includes(label))
    let otherLocked =
      lockedLabels->Array.some(label => Moderation.\"OTHER_SELF_LABELS"->Array.includes(label))
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msg({message: "Add a content warning"}))}
      style={Style.Array([Ui.web(Style.Object(dict{"maxWidth": V.toUnknown(400.)})), U.wFull])}
    >
      <View style={Style.Array([Ui.flex1, U.gapLg])}>
        <View style={Style.Array([Ui.gapSm])}>
          <Ui.Text style={Style.Array([U.text2xl, U.fontBold])}>
            {Lingui.trans(Lingui.msg({message: "Add a content warning"}))}
          </Ui.Text>
          <Ui.Text style={U.descriptionStyle(t)}>
            {Lingui.trans(
              Lingui.msg({
                message: "Please add any content warning labels that are applicable for the media you are posting.",
              }),
            )}
          </Ui.Text>
          {lockedLabels->Array.length > 0
            ? <Ui.Text style={U.descriptionStyle(t)}>
                {Lingui.trans(
                  Lingui.msg({
                    message: "Labels can be added when editing a post, but not removed.",
                  }),
                )}
              </Ui.Text>
            : React.null}
        </View>
        <View style={Style.Array([Ui.gapSm])}>
          <Ui.Text style={Style.Array([U.textMd, Ui.fontMedium])}>
            {Lingui.trans(Lingui.msg({message: "Adult Content"}))}
          </Ui.Text>
          <ToggleGroup
            label={l(Lingui.msg({message: "Adult Content labels"}))}
            values=labels
            disabled=adultLocked
            onChange={values => updateAdultLabels(values)}
          >
            <PanelGroup>
              {item(
                #sexual,
                l(Lingui.msg({message: "Suggestive"})),
                Lingui.trans(Lingui.msg({message: "Suggestive"})),
                Some(#trailing),
              )}
              {item(
                #nudity,
                l(Lingui.msg({message: "Nudity"})),
                Lingui.trans(Lingui.msg({message: "Nudity"})),
                Some(#both),
              )}
              {item(
                #porn,
                l(Lingui.msg({message: "Porn"})),
                Lingui.trans(Lingui.msg({message: "Adult"})),
                Some(#leading),
              )}
            </PanelGroup>
          </ToggleGroup>
          {labels->Array.includes(#sexual)
            ? <LabelDescriptionText>
                {Lingui.trans(Lingui.msg({message: "Pictures meant for adults."}))}
              </LabelDescriptionText>
            : labels->Array.includes(#nudity)
            ? <LabelDescriptionText>
              {Lingui.trans(Lingui.msg({message: "Artistic or non-erotic nudity."}))}
            </LabelDescriptionText>
            : labels->Array.includes(#porn)
            ? <LabelDescriptionText>
              {Lingui.trans(Lingui.msg({message: "Sexual activity or erotic nudity."}))}
            </LabelDescriptionText>
            : React.null}
        </View>
        <View style={Style.Array([Ui.gapSm])}>
          <Ui.Text style={Style.Array([U.textMd, Ui.fontMedium])}>
            {Lingui.trans(Lingui.msg({message: "Other"}))}
          </Ui.Text>
          <ToggleGroup
            label={l(Lingui.msg({message: "Adult Content labels"}))}
            values=labels
            disabled=otherLocked
            onChange={values => updateOtherLabels(values)}
          >
            {item(
              #"graphic-media",
              l(Lingui.msg({message: "Graphic Media"})),
              Lingui.trans(Lingui.msg({message: "Graphic Media"})),
              None,
            )}
          </ToggleGroup>
          {labels->Array.includes(#"graphic-media")
            ? <LabelDescriptionText>
                {Lingui.trans(
                  Lingui.msg({
                    message: "Media that may be disturbing or inappropriate for some audiences.",
                  }),
                )}
              </LabelDescriptionText>
            : React.null}
        </View>
        <U.Button
          label={l(Lingui.msg({message: "Done"}))}
          onPress={() => control->BadgeUi.close}
          color=#primary
          size=#large
          testID="confirmBtn"
        >
          <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Done"}))}</U.ButtonText>
        </U.Button>
      </View>
      {React.jsx(AltTextUi.dialogClose, dict{})}
    </BadgeUi.DialogScrollableInner>
  }
}

let \"LabelsBtn" = ({labels, ?lockedLabels, onChange}: props) => {
  let control = BadgeUi.useDialogControl()
  let lockedLabels = lockedLabels->Option.getOr([])
  let l = Lingui.useLingui().translate
  let hasLabel = labels->Array.length > 0
  let updateAdultLabels = newLabels =>
    onChange(updateLabels(labels, Moderation.\"ADULT_CONTENT_LABELS", newLabels))
  let updateOtherLabels = newLabels =>
    onChange(updateLabels(labels, Moderation.\"OTHER_SELF_LABELS", newLabels))
  <>
    <U.Button
      color=#secondary
      size=#small
      testID="labelsBtn"
      onPress={() => {
        Bindings.NativeApi.Keyboard.dismiss()
        control->BadgeUi.openDialog
      }}
      label={l(Lingui.msg({message: "Content warnings"}))}
      accessibilityHint={l(
        Lingui.msg({message: "Opens a dialog to add a content warning to your post"}),
      )}
    >
      <U.ButtonIcon
        icon={hasLabel
          ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
          : SvgIconShield.\"Shield_Stroke2_Corner0_Rounded"}
      />
      <U.ButtonText numberOfLines=1. maxFontSizeMultiplier=2.>
        {hasLabel
          ? Lingui.trans(Lingui.msg({message: "Labels added"}))
          : Lingui.trans(Lingui.msg({message: "Labels"}))}
      </U.ButtonText>
      <U.ButtonIcon
        icon={SvgIconChevron.\"TinyChevronBottom_Stroke2_Corner0_Rounded"} size=#"2xs"
      />
    </U.Button>
    <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
      {React.jsx(AltTextUi.dialogHandle, dict{})}
      <Inner labels lockedLabels updateAdultLabels updateOtherLabels />
    </BadgeUi.DialogOuter>
  </>
}

let \"LabelsBtn" = React.component(\"LabelsBtn")
