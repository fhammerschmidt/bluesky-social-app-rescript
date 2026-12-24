module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let iconName = result =>
  switch result {
  | Bindings.DynamicAppIcon.Name(name) if name != "" && name != "DEFAULT" => name
  | _ => "default_light"
  }

let setAppIcon = icon =>
  Bindings.DynamicAppIcon.setAppIcon(
    icon == "default_light" ? Nullable.null : Nullable.make(icon),
  )->iconName

let confirmAndroid = (l, title, onPress) =>
  Bindings.NativeApi.Alert.alert(
    title,
    l(Lingui.msgTag`The app will be restarted`),
    [
      {text: l(Lingui.msgTag`Cancel`), style: #cancel},
      {text: l(Lingui.msgTag`OK`), style: #default, onPress},
    ],
  )

module Group = {
  type props = {label: string, value: string, onChange: string => unit, children: React.element}

  let make = React.component(({label, value, onChange, children}: props) =>
    <AppIconUi.Group
      kind=#radio
      label
      values={[value]}
      maxSelections=1
      onChange={values =>
        switch values[0] {
        | Some(value) if Bindings.JsValue.isTruthy(value) => onChange(value)
        | _ => ()
        }}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flex1, RescriptUi.roundedMd, RescriptUi.overflowHidden])}
      >
        {children}
      </Bindings.NativeView>
    </AppIconUi.Group>
  )
}

module Row = {
  type props = {icon: AppIconTypes.icon, children: React.element, isEnd: bool}

  let make = React.component(({icon, children, isEnd}: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    <AppIconUi.Row label={l(Lingui.msgTag`Set app icon to ${Lingui.Text(icon.name)}`)} name=icon.id>
      {({hovered, pressed}) =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.pMd,
            RescriptUi.flexRow,
            RescriptUi.gapMd,
            RescriptUi.alignCenter,
            Style.Object(t.atoms.bg_contrast_25),
            hovered || pressed ? Style.Object(AppIconUi.bgContrast50(t.atoms)) : Style.False,
            Style.Object(AppIconUi.borderContrastHigh(t.atoms)),
            !isEnd ? AppIconUi.borderB : Style.False,
          ])}
        >
          {children}
          <SettingsActivityUi.Radio />
        </Bindings.NativeView>}
    </AppIconUi.Row>
  })
}

module RowText = {
  let make = React.component(({children}: SettingsScreenUi.childrenProps) => {
    let t = RescriptUi.useTheme()
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.fontSemiBold,
        RescriptUi.flex1,
        Style.Object(t.atoms.text_contrast_medium),
      ])}
      emoji=true
    >
      {children}
    </RescriptUi.Text>
  })
}

module AppIcon = {
  type props = {icon: AppIconTypes.icon, size?: float}

  let make = React.component(({icon, ?size}: props) => {
    let size = size->Option.getOr(50.)
    let {translate: l} = Lingui.useLingui()
    // The original image shortcut changes the native icon without updating this screen's radio state.
    let change = () => Bindings.DynamicAppIcon.setAppIcon(Nullable.make(icon.id))->ignore
    <AppIconUi.Pressable
      accessibilityLabel=icon.name
      accessibilityHint={l(Lingui.msgTag`Changes app icon`)}
      targetScale=0.95
      onPress={() =>
        if AppIconUi.isAndroid {
          confirmAndroid(
            l,
            l(Lingui.msgTag`Change app icon to "${Lingui.Text(icon.name)}"`),
            change,
          )
        } else {
          change()
        }}
    >
      <AppIconImage icon size />
    </AppIconUi.Pressable>
  })
}

type props = {key?: string}

let \"AppIconSettingsScreen" = React.component((_props: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let sets = UseAppIconSets.useAppIconSets()
  let (currentAppIcon, setCurrentAppIcon) = Bindings.ReactState.useLazyStringState(() =>
    Bindings.DynamicAppIcon.getAppIcon()->iconName
  )
  let onSetAppIcon = icon => {
    if AppIconUi.isAndroid {
      let next = switch sets.defaults->Array.find(i => i.id == icon) {
      | Some(i) => Some(i)
      | None => sets.core->Array.find(i => i.id == icon)
      }
      let title = switch next {
      | Some(next) => l(Lingui.msgTag`Change app icon to "${Lingui.Text(next.name)}"`)
      | None => l(Lingui.msgTag`Change app icon`)
      }
      confirmAndroid(l, title, () => setCurrentAppIcon(setAppIcon(icon)))
    } else {
      setCurrentAppIcon(setAppIcon(icon))
    }
  }
  let rows = icons =>
    icons
    ->Array.mapWithIndex((icon, i) =>
      <Row key=icon.id icon isEnd={i == icons->Array.length - 1}>
        <AppIcon icon key=icon.id size=40. />
        <RowText>{React.string(icon.name)}</RowText>
      </Row>
    )
    ->React.array
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "App Icon"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <AppIconUi.Content contentContainerStyle={Style.Array([AppIconUi.pLg])}>
      <Group label={l(Lingui.msgTag`Default icons`)} value=currentAppIcon onChange=onSetAppIcon>
        {rows(sets.defaults)}
      </Group>
      {AppIconUi.isInternal
        ? <>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                AppIconUi.mtXl,
                AppIconUi.mbSm,
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Bluesky+"}))}
            </RescriptUi.Text>
            <Group
              label={l(Lingui.msgTag`Bluesky+ icons`)} value=currentAppIcon onChange=onSetAppIcon
            >
              {rows(sets.core)}
            </Group>
          </>
        : React.null}
    </AppIconUi.Content>
  </SettingsScreenUi.Screen>
})
