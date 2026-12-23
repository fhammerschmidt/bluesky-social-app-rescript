// The installed React Native event shapes shared by application components.
type size = {width: float, height: float}
type sizeEvent = {nativeEvent: {"layout": size}}
type layout = {x: float, y: float, width: float, height: float}
type layoutNativeEvent = {layout: layout}
type layoutEvent = {nativeEvent: layoutNativeEvent}
type focusNativeEvent = {relatedTarget: Nullable.t<unknown>}
type focusEvent = {nativeEvent: focusNativeEvent}
type keyEvent = {nativeEvent: {"key": string}}
type hitSlop = {top: float, bottom: float, left: float, right: float}
type accessibilityState = {selected?: bool, expanded?: bool}
type accessibilityAction = {name: [#activate], label: string}

type contentOffset = {x: float, y: float}
type scrollEvent = {nativeEvent: {contentOffset: contentOffset}}
