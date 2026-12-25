module U = ConversationSettingsUi
type props = {children?: React.element}

let \"SubtleHoverWrapper" = ({?children}: props) => {
  let {state: hover, onIn: onHoverIn, onOut: onHoverOut} = UseInteractionState.useInteractionState()
  <U.PointerView onPointerEnter=onHoverIn onPointerLeave=onHoverOut style=U.pointer>
    <U.SubtleHover hover />
    {children->Option.getOr(React.null)}
  </U.PointerView>
}

let \"SubtleHoverWrapper" = React.component(\"SubtleHoverWrapper")
