let create = ({id}: ArchiveDbTypes.input): ArchiveDbTypes.t => {
  let store = MmkvStorage.make({id: id})
  {
    get: key =>
      switch MmkvStorage.getString(store, key) {
      | Some(value) => Found(value)
      | None => Missing
      },
    set: (key, value) => {
      MmkvStorage.set(store, key, value)
      Done
    },
    delete: key => {
      MmkvStorage.delete(store, key)
      Done
    },
    clear: () => {
      MmkvStorage.clearAll(store)
      Done
    },
  }
}
