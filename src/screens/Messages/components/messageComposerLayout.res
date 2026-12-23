type spaces = {md: float, lg: float}
@module("#/alf/tokens") external space: spaces = "space"

let getMessageComposerHorizontalPadding = bottomInset => [
  Bindings.JsValue.isTruthy(bottomInset) ? bottomInset : space.md,
  space.md,
]

type offsets = {stickyViewClosedOffset: float, chatScrollOffset: float}

let getMessageComposerKeyboardOffsets = bottomInset => {
  let stickyViewClosedOffset = Math.min(bottomInset, space.lg)
  {stickyViewClosedOffset, chatScrollOffset: bottomInset -. stickyViewClosedOffset}
}
