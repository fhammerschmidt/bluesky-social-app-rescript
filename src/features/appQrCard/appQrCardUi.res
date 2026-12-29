module Style = NativeStyle

type session = {hasSession: bool, accounts: array<unknown>}
@module("#/state/session") external useSession: unit => session = "useSession"

type storage
@module("#/storage") external device: storage = "device"

@module("#/storage")
external useDismissedAt: (storage, array<string>) => (Nullable.t<float>, float => unit) =
  "useStorage"

type shellLayout = {footerHeight: Reanimated.sharedValue<float>}

@module("#/state/shell/shellLayout")
external useShellLayout: unit => shellLayout = "useShellLayout"

type lightPalette = {
  primary_200: string,
  primary_400: string,
  primary_950: string,
  primary_700: string,
  primary_500: string,
  primary_900: string,
}

@module("#/alf/alfThemes") external lightPalette: lightPalette = "lightPalette"

@get external appQrCardEnable: PostUi.features => string = "WebAppQrCardEnable"

module Logo = {
  type props = {allowVariants: bool, fill: string, width: float}
  @module("#/view/icons/Logo") external make: React.component<props> = "Logo"
}

module Button = {
  type props = {
    label: string,
    size: [#tiny],
    shape: [#round],
    color: [#secondary],
    variant: [#ghost],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
