let timeout = ms => Promise.make((resolve, _) => Bindings.Timer.setTimeout(resolve, ms)->ignore)
