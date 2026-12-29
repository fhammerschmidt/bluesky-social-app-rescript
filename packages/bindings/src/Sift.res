type t
type placement = [#top | #"top-start" | #"top-end" | #bottom | #"bottom-start" | #"bottom-end"]
type options = {offset: float, placement?: placement, dynamicWidth?: bool}
@module("@bsky.app/sift") external useSift: options => t = "useSift"
@get external targetProps: t => dict<unknown> = "targetProps"

type refs = {setAnchor: NativeView.anchorRef}
@get external refs: t => refs = "refs"
@send external updatePosition: t => unknown = "updatePosition"

// The pinned Sift useSift hook creates this closed set of target props.
type inputTarget = {
  ref: ReactRef.t<NativeTextInput.target>,
  role: [#combobox],
  @as("aria-controls") ariaControls: string,
  @as("aria-expanded") ariaExpanded: bool,
  @as("aria-autocomplete") ariaAutocomplete: [#list],
}

@get external inputTarget: t => inputTarget = "targetProps"

type rowControls = {role: string, @as("aria-selected") ariaSelected: bool, onPress: unit => unit}

type row<'item> = {
  index: int,
  isFirst: bool,
  isLast: bool,
  active: bool,
  props: rowControls,
  item: 'item,
}

module Dropdown = {
  type props<'item> = {
    sift: t,
    data: array<'item>,
    render: row<'item> => React.element,
    outerStyle?: NativeStyle.t,
    innerStyle?: NativeStyle.t,
    onSelect?: 'item => unit,
    onDismiss?: unit => unit,
    inverted?: bool,
  }

  @module("@bsky.app/sift") external make: React.component<props<'item>> = "Sift"
}

module Item = {
  type interaction = {pressed: bool, hovered: bool}

  type props = {
    role: string,
    @as("aria-selected") ariaSelected: bool,
    onPress: unit => unit,
    @as("aria-label") ariaLabel?: string,
    accessibilityLabel?: string,
    accessibilityHint?: string,
    style: interaction => NativeStyle.t,
    children: React.element,
  }

  @module("@bsky.app/sift") external make: React.component<props> = "SiftItem"
}
