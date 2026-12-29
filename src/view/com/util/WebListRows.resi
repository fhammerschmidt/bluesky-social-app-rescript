let useResizeObserver: (WebListRowsTypes.domRef, option<(float, float) => unit>) => unit

module Visibility: {
  let make: React.component<WebListRowsTypes.visibilityProps>
}

module EdgeVisibility: {
  let make: React.component<WebListRowsTypes.edgeProps>
}

module Row: {
  let make: React.component<WebListRowsTypes.rowProps>
}

module FindablePlaceholder: {
  let make: React.component<WebListRowsTypes.placeholderProps>
}
