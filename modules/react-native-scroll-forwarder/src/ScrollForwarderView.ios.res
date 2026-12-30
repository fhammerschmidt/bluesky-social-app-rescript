type props = ScrollForwarderProps.props

@react.componentWithProps
let make = ({?children} as props: props) =>
  React.jsx(
    ScrollForwarderProps.nativeView,
    ScrollForwarderProps.iosProps(props, {style: {flex: 1}, children}),
  )

let \"ScrollForwarderView" = make
