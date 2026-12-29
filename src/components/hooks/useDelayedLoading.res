let useDelayedLoading = (delay, isActuallyLoading) => {
  let (isDelayActive, setIsDelayActive) = React.useState(() => isActuallyLoading)
  React.useEffect2(() => {
    if isDelayActive {
      let timeout = Timer.setTimeout(() => setIsDelayActive(_ => false), delay)
      Some(() => Timer.clearTimeout(timeout))
    } else {
      None
    }
  }, (isDelayActive, delay))
  isDelayActive || isActuallyLoading
}
