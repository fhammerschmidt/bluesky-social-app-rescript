type hoverProps = {onPointerEnter: NativeEvents.pointerEvent => unit, onPointerLeave: unit => unit}
type result = {hovered: bool, hoverProps: option<hoverProps>}

let useCardHover = () => {
  let {state: hovered, onIn, onOut} = UseInteractionState.useInteractionState()
  {
    hovered,
    hoverProps: AppEnv.isWeb
      ? Some({
          onPointerEnter: event =>
            if event.nativeEvent.pointerType !== "touch" {
              onIn()
            },
          onPointerLeave: onOut,
        })
      : None,
  }
}
