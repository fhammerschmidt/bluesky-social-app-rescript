let createId = id => `react-query-cache-${id}`

let createPersistedQueryStorage = id => {
  let store = ArchiveDb.create({id: createId(id)})

  (
    {
      getItem: async key => {
        let value = await ArchiveDbTypes.awaitRead(store.get(key))
        value->Nullable.fromOption->Nullable.toOption->Null.fromOption
      },
      setItem: async (key, value) => {
        let _ = await ArchiveDbTypes.awaitWrite(store.set(key, value))
      },
      removeItem: async key => {
        let _ = await ArchiveDbTypes.awaitWrite(store.delete(key))
      },
    }: ReactQueryPersistence.storage
  )
}

let clearPersistedQueryStorage = async id => {
  let store = ArchiveDb.create({id: createId(id)})
  let _ = await ArchiveDbTypes.awaitWrite(store.clear())
}
