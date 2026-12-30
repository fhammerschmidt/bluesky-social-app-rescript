// Observe font scaling without rerendering on ordinary screen size changes.
let useNativeFontScale = () => {
  let (scale, setScale) = ReactState.useFloatState(
    NativeDimensions.get("window")->NativeDimensions.fontScale,
  )
  React.useEffect0(() => {
    let sub = NativeDimensions.addFontScaleListener((
      {?windowDimensions}: NativeDimensions.fontScaleChange,
    ) => windowDimensions->Option.forEach(window => setScale(NativeDimensions.fontScale(window))))
    Some(() => NativeDimensions.remove(sub))
  })
  scale
}
