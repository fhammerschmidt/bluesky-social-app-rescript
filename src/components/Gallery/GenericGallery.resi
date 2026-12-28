type galleryRef = {scrollIntoView: float => unit}

type itemFocusProps = {
  focusRef: ReactRef.callback<unknown>,
  tabIndex: option<int>,
  onFocus: unit => unit,
}

type rootProps = {
  children?: React.element,
  footer?: React.element,
  label: string,
  testID?: string,
  ref?: ReactRef.t<galleryRef>,
  stretch?: bool,
  snapToItems?: bool,
  onIndexChange?: (float, float) => unit,
}

type itemProps = {
  children: ReactElements.RenderChild.t<itemFocusProps>,
  label?: string,
  testID?: string,
}

let \"Root": React.component<rootProps>
let \"Item": React.component<itemProps>
let \"Bleed": React.component<Bleed.props>
let \"PageDots": React.component<PageDots.props>
let \"ITEM_GAP": float
let useGalleryBleed: unit => Bleed.context
let useGalleryContext: unit => GalleryContext.context
let useItemCursorStyle: unit => NativeStyle.t

module RootView: {
  let make: React.component<rootProps>
}

module ItemView: {
  let make: React.component<itemProps>
}
