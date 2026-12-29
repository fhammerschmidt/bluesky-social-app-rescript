type themeChoice = [#system | #light | #dim | #dark]
type themeItem = {name: themeChoice, label: string}

let themes = [
  {name: #system, label: "System"},
  {name: #light, label: "Light"},
  {name: #dim, label: "Dim"},
  {name: #dark, label: "Dark"},
]

type buttonPresentation = {
  testID: string,
  label: string,
  color: Button.color,
  size: Button.size,
  shape: Button.shape,
  children: React.element,
}

@val @scope("Object")
external buttonProps: (@as(json`{}`) _, 'host, buttonPresentation) => Button.nodeProps = "assign"

let triggerButton = (host, label) =>
  React.jsx(
    Button.make,
    buttonProps(
      host,
      {
        testID: "storybookThemeMenu",
        label,
        color: #secondary,
        size: #small,
        shape: #round,
        children: <Button.Icon icon={SvgIconSettings.\"SettingsGear2_Stroke2_Corner0_Rounded"} />,
      },
    ),
  )

@react.component
let make = () => {
  let {colorMode, darkTheme} = ShellState.useThemePrefs()
  let {?setColorMode, ?setDarkTheme} = ShellState.useSetThemePrefs()
  let selectedTheme: option<themeChoice> = switch colorMode {
  | #dark => darkTheme->Option.map(value => (value :> themeChoice))
  | #system => Some(#system)
  | #light => Some(#light)
  }
  <Menu.RootView>
    <Menu.TriggerView label="Choose Storybook theme">
      {trigger =>
        switch trigger {
        | MenuTypes.Native({props}) => triggerButton(props, props.accessibilityLabel)
        | Web({props}) => triggerButton(props, props.accessibilityLabel)
        }}
    </Menu.TriggerView>
    <Menu.OuterView>
      <Menu.LabelTextView>{React.string("Theme")}</Menu.LabelTextView>
      <Menu.GroupView>
        {themes
        ->Array.map(({name, label}) => {
          let value = (name :> string)
          <Menu.ItemView
            key=value
            testID={`storybookTheme-${value}`}
            label={`Set theme to ${label}`}
            accessibilityState={{selected: selectedTheme === Some(name)}}
            onPress={_ =>
              switch name {
              | #system => Option.getOrThrow(setColorMode)(#system)
              | #light => Option.getOrThrow(setColorMode)(#light)
              | #dim =>
                Option.getOrThrow(setColorMode)(#dark)
                Option.getOrThrow(setDarkTheme)(Some(#dim))
              | #dark =>
                Option.getOrThrow(setColorMode)(#dark)
                Option.getOrThrow(setDarkTheme)(Some(#dark))
              }}
          >
            <Menu.ItemTextView>{React.string(label)}</Menu.ItemTextView>
            <Menu.ItemRadioView selected={selectedTheme === Some(name)} />
          </Menu.ItemView>
        })
        ->React.array}
      </Menu.GroupView>
    </Menu.OuterView>
  </Menu.RootView>
}

let \"ThemeMenu" = make
