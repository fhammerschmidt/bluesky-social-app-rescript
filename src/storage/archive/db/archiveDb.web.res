let create = ({id}: ArchiveDbTypes.input): ArchiveDbTypes.t => {
  let store = IdbKeyval.createStore(id, id)
  {
    get: key => PendingRead(IdbKeyval.getString(key, store)),
    set: (key, value) => PendingWrite(IdbKeyval.setString(key, value, store)),
    delete: key => PendingWrite(IdbKeyval.delete(key, store)),
    clear: () => PendingWrite(IdbKeyval.clear(store)),
  }
}
