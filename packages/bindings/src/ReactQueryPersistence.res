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

// A persister can use the application's existing snapshot serializer and parser.
type serializedPersisterOptions<'data> = {
  storage: storage,
  key: string,
  serialize: 'data => string,
  deserialize: string => 'data,
}

@module("@tanstack/query-async-storage-persister")
external createSerializedAsyncStoragePersister: serializedPersisterOptions<'data> => persister =
  "createAsyncStoragePersister"

type dehydrateQuery = {
  queryKey: ReactQuery.queryKey,
  queryHash: string,
  state: {status: ReactQuery.FetchState.status},
}

type dehydrateOptions = {
  shouldDehydrateMutation: unknown => bool,
  shouldDehydrateQuery: dehydrateQuery => bool,
}

type providerPersistOptions = {
  persister: persister,
  dehydrateOptions: dehydrateOptions,
  buster: string,
}

module Provider = {
  type props = {
    client: ReactQuery.client,
    persistOptions: providerPersistOptions,
    children: React.element,
  }

  @module("@tanstack/react-query-persist-client")
  external make: React.component<props> = "PersistQueryClientProvider"
}
