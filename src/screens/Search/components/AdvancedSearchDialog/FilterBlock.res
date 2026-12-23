module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module Menu = LanguagePickerUi.Menu
module Dropdown = AdvancedSearchDropdown
module Utils = AdvancedSearchUtils
module Labels = AdvancedSearchHooks

module Auto = {
  let make = AutocompleteInput.\"AutocompleteInput"
}

module Clear = {
  let make = ClearableInput.\"ClearableInput"
}

module RemoveButton = {
  type props = {
    label: string,
    size: [#small],
    color: [#secondary],
    shape: [#round],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type props = {
  filter: Utils.filter,
  onChange: dict<string> => unit,
  onRemove: unit => unit,
  onSubmitEditing: option<unit => unit>,
}

let \"FilterBlock" = React.component((props: props) => {
  let {filter, onChange, onRemove, onSubmitEditing} = props
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let labels = Labels.useFilterFieldLabels()
  <View
    style={Style.Array([
      Ui.gapSm,
      Ui.pMd,
      Ui.roundedMd,
      Ui.border,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <View style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
      <Menu.Root>
        <Menu.Trigger
          label={l(
            Lingui.msg({
              message: Lingui.macroTemplate`Include or exclude matching posts (currently: ${Lingui.Text(
                filter.mode === #exclude
                  ? l(Lingui.msg({message: "Exclude", comment: "Advanced search filter"}))
                  : l(Lingui.msg({message: "Include", comment: "Advanced search filter"})),
              )})`,
            }),
          )}
        >
          {trigger =>
            Dropdown.triggerButton(trigger.props, () =>
              filter.mode === #exclude
                ? l(Lingui.msg({message: "Exclude", comment: "Advanced search filter"}))
                : l(Lingui.msg({message: "Include", comment: "Advanced search filter"}))
            )}
        </Menu.Trigger>
        <Menu.Outer>
          <Menu.Group>
            <Menu.Item
              label={l(Lingui.msg({message: "Include", comment: "Advanced search filter"}))}
              onPress={() => onChange(dict{"mode": "include"})}
            >
              <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Include"}))}</Menu.ItemText>
              <Menu.ItemRadio selected={filter.mode === #"include"} />
            </Menu.Item>
            <Menu.Item
              label={l(Lingui.msg({message: "Exclude", comment: "Advanced search filter"}))}
              onPress={() => onChange(dict{"mode": "exclude"})}
            >
              <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Exclude"}))}</Menu.ItemText>
              <Menu.ItemRadio selected={filter.mode === #exclude} />
            </Menu.Item>
          </Menu.Group>
        </Menu.Outer>
      </Menu.Root>
      <Menu.Root>
        <Menu.Trigger
          label={l(
            Lingui.msg({
              message: Lingui.macroTemplate`Select filter type (currently: ${Lingui.Text(
                Labels.labelOf(labels, filter.field).title,
              )})`,
            }),
          )}
        >
          {trigger =>
            Dropdown.triggerButton(trigger.props, () => Labels.labelOf(labels, filter.field).title)}
        </Menu.Trigger>
        <Menu.Outer>
          <Menu.Group>
            {Utils.\"FILTER_FIELDS"
            ->Array.map(field =>
              // Switching field type clears only the previous field's value.
              <Menu.Item
                key={field :> string}
                label={Labels.labelOf(labels, field).title}
                onPress={() => onChange(dict{"field": (field :> string), "value": ""})}
              >
                <Menu.ItemText>{React.string(Labels.labelOf(labels, field).title)}</Menu.ItemText>
                <Menu.ItemRadio selected={filter.field === field} />
              </Menu.Item>
            )
            ->React.array}
          </Menu.Group>
        </Menu.Outer>
      </Menu.Root>
      <View style={Style.Array([Ui.flex1])} />
      <RemoveButton
        label={l(Lingui.msg({message: "Remove filter", comment: "Advanced search filter"}))}
        size=#small
        color=#secondary
        shape=#round
        onPress=onRemove
      >
        <Dropdown.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </RemoveButton>
    </View>
    {Utils.\"HANDLE_FIELDS"->Set.has(filter.field)
      ? <Auto
          label={Labels.labelOf(labels, filter.field).label}
          value={filter.value}
          placeholder=None
          onChangeText={text => onChange(dict{"value": text})}
          onSubmitEditing
        />
      : <Clear
          label={Labels.labelOf(labels, filter.field).label}
          value={filter.value}
          placeholder=None
          onChangeText={text => onChange(dict{"value": text})}
          onSubmitEditing
        />}
  </View>
})
