let useDedupe = (timeout: option<float>) => {
  let timeout = timeout->Option.getOr(250.0)
  let canDo = React.useRef(true)
  React.useCallback1(cb => {
    if canDo.current {
      canDo.current = false
      Timer.setTimeout(() => canDo.current = true, timeout)->ignore
      cb()->ignore
      true
    } else {
      false
    }
  }, [timeout])
}
