module Style = NativeStyle

type kind = Feed({testID: string, feedContext: Nullable.t<string>}) | Standalone

type props = {
  kind: kind,
  style: Style.t,
  href: string,
  onBeforePress: unit => unit,
  children: array<React.element>,
  ref?: ReactRef.t<NativeView.node>,
}

@get external rawRef: props => ReactRef.t<NativeView.node> = "ref"
type feedDataSet = {feedContext: Nullable.t<string>}

type feedLink = {
  testID: string,
  style: Style.t,
  href: string,
  noFeedback: bool,
  accessible: bool,
  onBeforePress: unit => unit,
  dataSet: feedDataSet,
  onPointerEnter: unit => unit,
  onPointerLeave: unit => unit,
  children: array<React.element>,
  ref: ReactRef.t<NativeView.node>,
}

type standaloneLink = {
  href: string,
  style: Style.t,
  onBeforePress: unit => unit,
  onPointerEnter: unit => unit,
  onPointerLeave: unit => unit,
  children: array<React.element>,
  ref: ReactRef.t<NativeView.node>,
}

@module("#/view/com/util/LegacyLink") external feedLink: React.component<feedLink> = "Link"

@module("#/view/com/util/LegacyLink")
external standaloneLink: React.component<standaloneLink> = "Link"

// Keep local hover updates in the link chrome. The original production
// compiler keeps its post children stable. Bleed injects the actual host ref
// and style via cloneElement; forward both unchanged in React 19.
let make = React.component(@directive("'use no memo'") (props: props) => {
  let (hover, setHover) = ReactState.useBoolState(false)
  let onPointerEnter = React.useCallback1(() => setHover(true), [setHover])
  let onPointerLeave = React.useCallback1(() => setHover(false), [setHover])
  let children = [<SubtleHover hover />, ...props.children]
  switch props.kind {
  | Feed({testID, feedContext}) =>
    React.jsxs(
      feedLink,
      {
        testID,
        style: props.style,
        href: props.href,
        noFeedback: true,
        accessible: false,
        onBeforePress: props.onBeforePress,
        dataSet: {feedContext: feedContext},
        onPointerEnter,
        onPointerLeave,
        children,
        ref: rawRef(props),
      },
    )
  | Standalone =>
    React.jsxs(
      standaloneLink,
      {
        href: props.href,
        style: props.style,
        onBeforePress: props.onBeforePress,
        onPointerEnter,
        onPointerLeave,
        children,
        ref: rawRef(props),
      },
    )
  }
})
