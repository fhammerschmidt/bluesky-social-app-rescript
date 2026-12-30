type options = {immediate?: bool}

// Load local emoji-mart data once per page; a failed load is not retried.
let loadRequested = ref(false)

@val
external importData: @as("@emoji-mart/data") _ => promise<{@as("default") data: EmojiMart.data}> =
  "import"

let loadEmojiData = async () => {
  if !loadRequested.contents {
    loadRequested.contents = true
    try {
      let {data} = await importData()
      EmojiMart.init({data: data})->ignore
    } catch {
    | _ => ()
    }
  }
}

let useWebPreloadEmoji = options => {
  let immediate = options->Option.flatMap(({?immediate}: options) => immediate)->Option.getOr(false)
  if immediate {
    loadEmojiData()->ignore
  }
  loadEmojiData
}
