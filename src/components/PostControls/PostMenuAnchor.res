type control = ConvoUi.menuControl
type openOptions
@module("#/components/Menu") external useMenuControl: unit => control = "useMenuControl"
@send external openRaw: (control, Nullable.t<openOptions>) => unknown = "open"
type openOverride = {@as("open") openMenu: Nullable.t<openOptions> => unit}

let lazyControl = (control, setHasBeenOpen, afterOpen) =>
  JsObject.copyWithOverrides(
    control,
    {
      openMenu: options => {
        // The original delays opening by one timer turn so items mount first.
        setHasBeenOpen(true)
        Timer.setTimeoutDefaultReturning(() => openRaw(control, options))->ignore
        afterOpen()
      },
    },
  )

module Root = {
  type props = {control: control, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

@get external triggerLabel: dict<unknown> => string = "accessibilityLabel"

@obj
external buttonStart: (
  ~testID: string,
  ~big: Nullable.t<bool>,
  ~label: string,
) => PostControlButton.props = ""

@obj
external buttonFinish: (
  ~hitSlop: Nullable.t<NativeEvents.insets>,
  ~children: ReactElements.RenderChild.t<PostControlButton.buttonContext>,
) => dict<unknown> = ""

@obj
external shareFinish: (
  ~onLongPress: option<unit => unit>,
  ~hitSlop: Nullable.t<NativeEvents.insets>,
  ~children: ReactElements.RenderChild.t<PostControlButton.buttonContext>,
) => dict<unknown> = ""
