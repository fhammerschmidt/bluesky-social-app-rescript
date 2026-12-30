@react.componentWithProps
let make = (props: FABInner.props) => {
  let {gtMobile} = Breakpoints.useBreakpoints()
  if AppEnv.isNative && gtMobile {
    React.null
  } else {
    <FABInner {...props} />
  }
}

let \"FAB" = make
