module Style = NativeStyle

type actorsParams = {actors: array<string>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfiles: RescriptAtproto.Client.method<actorsParams, AccountListUi.profilesResult> =
  "getProfiles"

@module("#/state/queries/profile")
external profilesQueryKey: array<string> => (string, array<string>) = "profilesQueryKey"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

type pressable

@module("#/lib/custom-animations/PressableScale")
external pressableScale: pressable = "PressableScale"

@module("#/alf") external nativePressable: pressable => option<pressable> = "native"

module DismissButton = {
  type props = {
    label: string,
    variant: [#solid],
    color: [#secondary_inverted],
    size: [#small],
    shape: [#round],
    @as("PressableComponent") pressableComponent?: pressable,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ErrorBoundary = {
  type props = {children: React.element}
  @module("#/view/com/util/ErrorBoundary") external make: React.component<props> = "ErrorBoundary"
}
