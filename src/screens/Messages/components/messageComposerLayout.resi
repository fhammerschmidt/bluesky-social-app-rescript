// Keep a gutter when the containing window has no bottom safe-area inset.
let getMessageComposerHorizontalPadding: float => array<float>
type offsets = {stickyViewClosedOffset: float, chatScrollOffset: float}
// Keep the keyboard offset from consuming the composer's minimum bottom gap.
let getMessageComposerKeyboardOffsets: float => offsets
