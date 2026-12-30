let emojis = ref(None)

let useGetEmojis = () =>
  React.useCallback0(async () =>
    switch emojis.contents {
    | Some(data) => data
    | None =>
      let data = await GetEmojis.getEmojis()
      emojis := Some(data)
      data
    }
  )
