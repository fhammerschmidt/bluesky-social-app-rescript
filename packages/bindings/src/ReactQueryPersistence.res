// Preserve the native TanStack persistence adapter and hydration Promise.
type storage = {
  getItem: string => promise<Null.t<string>>,
  setItem: (string, string) => promise<unit>,
  removeItem: string => promise<unit>,
}

type persister
type persisterOptions = {storage: storage, key: string}

@module("@tanstack/query-async-storage-persister")
external createAsyncStoragePersister: persisterOptions => persister = "createAsyncStoragePersister"

type persistOptions = {queryClient: ReactQuery.client, persister: persister, maxAge: float}

@module("@tanstack/react-query-persist-client")
external persistQueryClient: persistOptions => (unit => unit, promise<unit>) = "persistQueryClient"
