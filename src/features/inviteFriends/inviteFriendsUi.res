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
