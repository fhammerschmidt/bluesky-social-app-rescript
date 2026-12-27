type value = {
  isWithinSplitView: bool,
  isWithinLeftPanel: bool,
  isWithinRightPanel: bool,
}

let context = React.createContext({
  isWithinSplitView: false,
  isWithinLeftPanel: false,
  isWithinRightPanel: false,
})

module Provider = {
  let make = React.Context.provider(context)
}

type side = [#left | #right]
type props = {children: React.element, side: side}

@react.componentWithProps
let make = ({children, side}: props) => {
  let value = React.useMemo1(() => {
    isWithinSplitView: true,
    isWithinLeftPanel: side === #left,
    isWithinRightPanel: side === #right,
  }, [side])
  <Provider value>{children}</Provider>
}

let \"SplitViewProvider" = make
let useIsWithinSplitView = () => React.useContext(context)
