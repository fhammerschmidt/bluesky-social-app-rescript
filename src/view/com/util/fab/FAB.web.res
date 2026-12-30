@react.componentWithProps
let make = (props: FABInner.props) => {
  let {gtMobile} = Breakpoints.useBreakpoints()
  if gtMobile {
    <NativeView />
  } else {
    <FABInner {...props} />
  }
}

let \"FAB" = make
