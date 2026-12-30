type options = {minItemHeight?: float, screenHeightOffset?: float}

let useInitialNumToRender = (options: option<options>) => {
  let {?minItemHeight, ?screenHeightOffset} = options->Option.getOr({})
  let {height} = NativeDimensions.useWindowDimensions()
  let {top} = NativeSafeArea.useInsets()
  let bottomBarHeight = UseBottomBarOffset.useBottomBarOffset(None)
  let finalHeight = height - screenHeightOffset->Option.getOr(0.) - top - bottomBarHeight
  let minItems = Math.floor(finalHeight / minItemHeight->Option.getOr(100.))
  if minItems < 1. {
    1.
  } else {
    minItems
  }
}
