module Style = Bindings.NativeStyle

type storage
@module("#/storage") external device: storage = "device"

@module("#/storage")
external useThemeStorage: (
  storage,
  array<string>,
) => (Nullable.t<Themes.key>, option<Themes.key> => unit) = "useStorage"

@module("#/storage")
external usePromoStorage: (storage, array<string>) => (option<bool>, option<bool> => unit) =
  "useStorage"

module MenuTrigger = {
  type props = {
    label: string,
    hint: string,
    children: LanguagePickerUi.Menu.trigger => React.element,
  }

  @module("#/components/Menu") external make: React.component<props> = "Trigger"
}

type controlProps = {control: BadgeUi.dialogControl, onClose?: unit => unit}

module DialogOuter = {
  type props = {
    control: BadgeUi.dialogControl,
    onClose: option<unit => unit>,
    nativeOptions: BadgeUi.DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Screen = {
  type props = {minimalShell?: bool, noInsetTop?: bool, style?: Style.t, children?: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Screen"
}

module Button = {
  type props = {
    label: string,
    color: [#primary | #negative],
    size: [#large],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
