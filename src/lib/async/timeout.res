let timeout = ms => Promise.make((resolve, _) => Timer.setTimeout(resolve, ms)->ignore)
