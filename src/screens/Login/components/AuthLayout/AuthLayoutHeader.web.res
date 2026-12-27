// The existing web header is intentionally inactive until the web redesign.
type outerProps = {children: React.element}
type contentProps = {children?: React.element}
type logoProps = {}
type slotProps = LayoutHeaderUi.Slot.props
let \"Slot" = LayoutHeaderUi.Slot.make
@react.componentWithProps let \"Outer" = (_: outerProps) => React.null
@react.componentWithProps let \"Content" = (_: contentProps) => React.null
@react.componentWithProps let \"Logo" = (_: logoProps) => React.null
let \"BackButton" = React.component((_: dict<unknown>) => React.null)
