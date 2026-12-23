type t
type placement = [#top | #"top-start" | #"top-end" | #bottom | #"bottom-start" | #"bottom-end"]
type options = {offset: float, placement: placement, dynamicWidth?: bool}
@module("@bsky.app/sift") external useSift: options => t = "useSift"
@get external targetProps: t => dict<unknown> = "targetProps"

type refs = {setAnchor: NativeView.anchorRef}
@get external refs: t => refs = "refs"
@send external updatePosition: t => unknown = "updatePosition"
