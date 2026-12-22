let wait = async (delay, value) => {
  await Promise.all2((
    value,
    Promise.make((resolve, _) => Bindings.Timer.setTimeout(resolve, delay)->ignore),
  ))->Promise.thenResolve(((value, _)) => value)
}
