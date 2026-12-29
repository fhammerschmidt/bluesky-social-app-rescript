let fuse = ref(None)

let useEmojiSearch = () => {
  let getEmojis = EmojiData.useGetEmojis()
  React.useCallback1(async (query, limit) => {
    let instance = switch fuse.contents {
    | Some(instance) => instance
    | None =>
      let data = await getEmojis()
      let instance = Fuse.make(data.emojis->JsObject.values, {keys: ["search"], threshold: 0.3})
      fuse := Some(instance)
      instance
    }
    instance
    ->Fuse.search(query, {limit: limit->Option.getOr(8.)})
    ->Array.map(result => {
      let emoji = result.Fuse.item
      AutocompleteItemTypes.Emoji({
        key: EmojiMart.id(emoji),
        value: (EmojiMart.skins(emoji)->Array.getUnsafe(0)).native_,
        emoji,
      })
    })
  }, [getEmojis])
}
