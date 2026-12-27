type value = {
  isWithinSplitView: bool,
  isWithinLeftPanel: bool,
  isWithinRightPanel: bool,
}

type side = [#left | #right]
type props = {children: React.element, side: side}
let make: React.component<props>
let \"SplitViewProvider": React.component<props>
let useIsWithinSplitView: unit => value
