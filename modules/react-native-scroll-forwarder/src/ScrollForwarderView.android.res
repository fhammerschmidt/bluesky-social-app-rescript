type props = ScrollForwarderProps.props

@react.componentWithProps
let make = ({?children} as props: props) =>
  // Empty header space falls through to the pager beneath the overlay.
  React.jsx(
    ScrollForwarderProps.nativeView,
    ScrollForwarderProps.androidProps(props, {pointerEvents: #"box-none", children}),
  )

let \"ScrollForwarderView" = make
