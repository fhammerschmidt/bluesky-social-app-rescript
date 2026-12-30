// Return the last value that stayed unchanged for the given delay.
let useDebouncedValue = (value, delayMs) => {
  let (previous, setPrevious) = ReactState.useDataDispatchState(value)
  React.useEffect2(() => {
    let timeout = Timer.setTimeoutReturning(
      () => ReactState.dispatchValue(setPrevious)(value),
      delayMs,
    )
    Some(() => Timer.clearTimeout(timeout))
  }, (value, delayMs))
  previous
}
