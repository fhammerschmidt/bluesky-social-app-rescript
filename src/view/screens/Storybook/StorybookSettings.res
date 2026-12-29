module Style = NativeStyle
module Ui = RescriptUi

type sample = {label: string, caption: string, icon: TEMPLATE.icon}

let samples = [
  {label: "Account", caption: "Account", icon: SvgIconPerson.\"Person_Stroke2_Corner2_Rounded"},
  {
    label: "Privacy and security",
    caption: "Privacy and security",
    icon: SvgIconPaintRoller.\"PaintRoller_Stroke2_Corner2_Rounded",
  },
  {
    label: "Moderation",
    caption: "Moderation",
    icon: SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded",
  },
  {
    label: "Content and media",
    caption: "Content and media",
    icon: SvgIconWindow.\"Window_Stroke2_Corner2_Rounded",
  },
  {
    label: "Accessibility and appearance",
    caption: "Accessibilty and appearance",
    icon: SvgIconPaintRoller.\"PaintRoller_Stroke2_Corner2_Rounded",
  },
  {label: "Languages", caption: "Languages", icon: SvgIconGlobe.\"Earth_Stroke2_Corner2_Rounded"},
  {
    label: "Help",
    caption: "Help",
    icon: SvgIconCircleQuestion.\"CircleQuestion_Stroke2_Corner2_Rounded",
  },
  {label: "About", caption: "About", icon: SvgIconBubbleInfo.\"BubbleInfo_Stroke2_Corner2_Rounded"},
]

let background = color => Style.Object(dict{"backgroundColor": JsValue.toUnknown(color)})
let show = message => LegacyToast.show(message, None)

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let primary = theme.palette.primary_500
  <NativeView
    style={Style.Object(
      dict{"marginLeft": JsValue.toUnknown(-20.), "marginRight": JsValue.toUnknown(-20.)},
    )}
  >
    <Typography.TextView
      style={Style.Object(
        dict{"marginLeft": JsValue.toUnknown(20.), "paddingBottom": JsValue.toUnknown(12.)},
      )}
    >
      {React.string("Settings")}
    </Typography.TextView>
    {samples
    ->Array.map(({label, caption, icon}) =>
      <SettingsList.LinkItemComponent key=label to={SettingsList.Path("/settings")} label>
        <SettingsList.ItemIconComponent icon />
        <SettingsList.ItemTextComponent>{React.string(caption)}</SettingsList.ItemTextComponent>
      </SettingsList.LinkItemComponent>
    )
    ->React.array}
    <SettingsList.DividerComponent />
    <SettingsList.PressableItemComponent
      destructive=true onPress={() => show("Sign out pressed")} label="Sign out"
    >
      <SettingsList.ItemTextComponent>{React.string("Sign out")}</SettingsList.ItemTextComponent>
    </SettingsList.PressableItemComponent>
    <SettingsList.ItemComponent style={Style.Array([Ui.mtXl])}>
      <SettingsList.ItemIconComponent icon={SvgIconPizza.\"Pizza_Stroke2_Corner0_Rounded"} />
      <SettingsList.ItemTextComponent>
        {React.string("Not pressable")}
      </SettingsList.ItemTextComponent>
    </SettingsList.ItemComponent>
    <SettingsList.PressableItemComponent
      onPress={() => show("Pressable pressed")} label="Pressable"
    >
      <SettingsList.ItemIconComponent icon={SvgIconAlien.\"Alien_Stroke2_Corner0_Rounded"} />
      <SettingsList.ItemTextComponent>{React.string("Pressable")}</SettingsList.ItemTextComponent>
    </SettingsList.PressableItemComponent>
    <SettingsList.LinkItemComponent
      to={SettingsList.Path("/settings")} label="Destructive link" destructive=true
    >
      <SettingsList.ItemIconComponent
        icon={SvgIconExplosion.\"Explosion_Stroke2_Corner0_Rounded"}
      />
      <SettingsList.ItemTextComponent>
        {React.string("Destructive link")}
      </SettingsList.ItemTextComponent>
    </SettingsList.LinkItemComponent>
    <SettingsList.PressableItemComponent
      label="Email" onPress={() => show("Email change dialog goes here")}
    >
      <SettingsList.ItemIconComponent icon={SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded"} />
      <SettingsList.ItemTextComponent>{React.string("Email")}</SettingsList.ItemTextComponent>
      <SettingsList.BadgeTextComponent>
        {React.string("hello@example.com")}
      </SettingsList.BadgeTextComponent>
    </SettingsList.PressableItemComponent>
    <SettingsList.PressableItemComponent
      onPress={() => show("Pressable pressed")}
      label="Protect your account"
      style={Style.Array([
        Alf.atoms->Dict.getUnsafe("my_sm"),
        Ui.mxLg,
        Ui.roundedMd,
        background(theme.palette.primary_50),
      ])}
      hoverStyle={Style.Array([background(theme.palette.primary_100)])}
      contentContainerStyle={Style.Array([Ui.roundedMd, Ui.pxLg])}
    >
      <SettingsList.ItemIconComponent
        icon={SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded"} color=primary
      />
      <SettingsList.ItemTextComponent
        style={Style.Array([
          Style.Object(dict{"color": JsValue.toUnknown(primary)}),
          Ui.fontSemiBold,
        ])}
      >
        {React.string("Protect your account")}
      </SettingsList.ItemTextComponent>
      <SettingsList.ChevronComponent color=primary />
    </SettingsList.PressableItemComponent>
    <SettingsList.DividerComponent />
    <SettingsList.ItemComponent>
      <SettingsList.ItemIconComponent
        icon={SvgIconBirthdayCake.\"BirthdayCake_Stroke2_Corner2_Rounded"}
      />
      <SettingsList.ItemTextComponent>{React.string("Birthday")}</SettingsList.ItemTextComponent>
      <SettingsList.BadgeButtonComponent
        label="Edit" onPress={_ => show("Show edit birthday dialog")}
      />
    </SettingsList.ItemComponent>
    <SettingsList.LinkItemComponent to={SettingsList.Path("/settings")} label="Long test">
      <SettingsList.ItemIconComponent
        icon={SvgIconExplosion.\"Explosion_Stroke2_Corner0_Rounded"}
      />
      <SettingsList.ItemTextComponent>
        {React.string(
          "long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long long",
        )}
      </SettingsList.ItemTextComponent>
    </SettingsList.LinkItemComponent>
  </NativeView>
}

let \"Settings" = make
