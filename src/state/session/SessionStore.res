type t = {
  getState: unit => SessionReducerTypes.state,
  subscribe: (unit => unit) => unit => unit,
  dispatch: SessionReducerTypes.action => unit,
}

// A full persisted account already has every field of the partial snapshot.
// Keep the original account object, including forward-compatible fields.
external persistedAccount: SessionAccount.t => PersistedSchema.currentAccount = "%identity"

let make = () => {
  // The persisted store has already been initialized before the provider mounts.
  let initialState = SessionReducer.getInitialState(
    PersistedStore.get(PersistedSchema.Key.session).accounts,
  )
  SessionLogging.addSessionDebugLog(ReducerInit({state: SessionLogging.redactState(initialState)}))
  let state = ref(initialState)
  let listeners = Set.make()
  {
    getState: () => state.contents,
    subscribe: listener => {
      listeners->Set.add(listener)->ignore
      () => listeners->Set.delete(listener)->ignore
    },
    dispatch: action => {
      let nextState = SessionReducer.reducer(state.contents, action)
      state := nextState

      // Persist synchronously without waiting for React to render.
      if nextState.needsPersist {
        nextState.needsPersist = false
        let persistedData: PersistedSchema.session = {
          accounts: nextState.accounts,
          currentAccount: nextState.accounts
          ->Array.find(account => Some(account.did) === nextState.currentBundleState.did)
          ->Option.map(persistedAccount),
        }
        SessionLogging.addSessionDebugLog(
          PersistedBroadcast({data: SessionLogging.redactPersistedSession(persistedData)}),
        )
        PersistedStore.write(PersistedSchema.Key.session, persistedData)->ignore
      }
      listeners->Set.forEach(listener => listener())
    },
  }
}
