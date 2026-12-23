module Menu = LanguagePickerUi.Menu
module JsValue = Bindings.JsValue
module ButtonText = LanguagePickerUi.ButtonText
module ButtonIcon = LanguagePickerUi.ButtonIcon

type icons = {native: TEMPLATE.icon, default: TEMPLATE.icon}
@module("#/alf") external platform: icons => TEMPLATE.icon = "platform"

type item<'a> = {value: 'a, label: string}

let render = (~value, ~onChange, ~options: array<item<'a>>, ~currentLabel, ~label, ~keyOf) => {
  let first = options->Array.getUnsafe(0)
  <Menu.Root>
    <Menu.Trigger label>
      {trigger =>
        React.jsxs(
          ConvoUi.rawButton,
          dict{
            ...trigger.props,
            "label": trigger.props->ConvoUi.triggerLabel,
            "size": JsValue.toUnknown("small"),
            "color": JsValue.toUnknown("secondary"),
            "children": JsValue.toUnknown(
              React.array([
                <ButtonText>{React.string(currentLabel)}</ButtonText>,
                <ButtonIcon
                  icon={platform({
                    native: SvgIconChevron.\"ChevronTopBottom_Stroke2_Corner0_Rounded",
                    default: SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
                  })}
                />,
              ]),
            ),
          },
        )}
    </Menu.Trigger>
    <Menu.Outer>
      <Menu.Item label={first.label} onPress={() => onChange(first.value)}>
        <Menu.ItemText>{React.string(first.label)}</Menu.ItemText>
        <Menu.ItemRadio selected={value === first.value} />
      </Menu.Item>
      {React.jsx(Menu.divider, dict{})}
      <Menu.Group>
        {options
        ->Array.mapWithIndex((option, index) =>
          index === 0
            ? React.null
            : <Menu.Item
                key={keyOf(option.value)}
                label={option.label}
                onPress={() => onChange(option.value)}
              >
                <Menu.ItemText>{React.string(option.label)}</Menu.ItemText>
                <Menu.ItemRadio selected={value === option.value} />
              </Menu.Item>
        )
        ->React.array}
      </Menu.Group>
    </Menu.Outer>
  </Menu.Root>
}
