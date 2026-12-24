module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
type props = {key?: string}

let \"SettingsListItem" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let icon = UseCurrentAppIcon.useCurrentAppIcon()
  <SettingsList.LinkItemComponent
    to={SettingsList.Path("/settings/app-icon")}
    label={l(Lingui.msgTag`App Icon`)}
    contentContainerStyle={Style.Array([SettingsAccountUi.alignStart])}
  >
    <SettingsList.ItemIconComponent icon=SvgIconShapes.\"Shapes_Stroke2_Corner0_Rounded" />
    <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
      <SettingsList.ItemTextComponent
        style={Style.Array([SettingsAccountUi.ptXs, RescriptUi.pbMd])}
      >
        {Lingui.trans(Lingui.msg({message: "App Icon"}))}
      </SettingsList.ItemTextComponent>
      <AppIconImage icon size=60. />
    </Bindings.NativeView>
  </SettingsList.LinkItemComponent>
})

let make = \"SettingsListItem"
