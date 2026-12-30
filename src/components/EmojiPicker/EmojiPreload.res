type options = {immediate?: bool}

// Native has no emoji-mart picker and needs no data preloading.
let useWebPreloadEmoji = (_options: option<options>) => () => Promise.resolve()
