module Swift = ExpoSwiftMenu

let menuModifiers = [
  Swift.menuStyle(#button),
  Swift.buttonStyle(#plain),
  Swift.menuIndicator(#hidden),
]

module RootView = {
  @react.componentWithProps
  let make = ({control, trigger, ?onOpen, ?children}: InlineMenuTypes.nativeRootProps) => {
    let theme = RescriptUi.useTheme()
    React.useImperativeHandle0(Nullable.make(control.ref), () =>
      Nullable.make({
        DialogTypes.open_: _ => {
          if AppEnv.isDev {
            JsValue.consoleWarn("Inline menus cannot be opened programmatically on iOS")
          }
        },
        close: callback => callback->Option.forEach(f => f()),
      })
    )
    let groupModifiers = React.useMemo1(
      () => [Swift.onAppear(() => onOpen->Option.forEach(f => f()))],
      [onOpen],
    )
    <Swift.Host matchContents=true colorScheme=theme.scheme ignoreSafeArea=#all>
      <Swift.Menu
        label={<Swift.RNHostView matchContents=true>{trigger}</Swift.RNHostView>}
        modifiers=menuModifiers
      >
        <Swift.Group modifiers=groupModifiers ?children />
      </Swift.Menu>
    </Swift.Host>
  }
}

module SectionView = {
  @react.componentWithProps
  let make = ({?title, ?children}: InlineMenuTypes.nativeSectionProps) =>
    <Swift.Section ?title ?children />
}

module ItemView = {
  @react.componentWithProps
  let make = (
    {
      title,
      ?glyph,
      ?selected,
      destructive,
      disabled,
      ?testID,
      onPress,
    }: InlineMenuTypes.nativeItemProps,
  ) => {
    let customLabel = switch glyph {
    | Some(glyph) if glyph !== "" =>
      switch NanoSymbols.nativeSymbol(glyph) {
      | SfSymbol({name}) => Some(<Swift.Label title icon={<Swift.Image assetName=name />} />)
      | Image(_) => None
      }
    | _ => None
    }
    let modifiers = React.useMemo2(() =>
      Array.concat(
        disabled ? [Swift.disabled(true)] : [],
        switch testID {
        | Some(testID) if testID !== "" => [Swift.accessibilityIdentifier(testID)]
        | _ => []
        },
      )
    , (disabled, testID))
    let onIsOnChange = React.useCallback1(_ => onPress(), [onPress])
    let label = Option.isSome(customLabel) ? None : Some(title)
    switch selected {
    | Some(selected) =>
      <Swift.Toggle isOn=selected onIsOnChange ?label modifiers children=?customLabel />
    | None =>
      <Swift.Button
        role=?{destructive ? Some(#destructive) : None}
        onPress
        ?label
        modifiers
        children=?customLabel
      />
    }
  }
}

let \"NativeRoot" = RootView.make
let \"NativeSection" = SectionView.make
let \"NativeItem" = ItemView.make
