@tag("type")
type t =
  | @as("starterpack") StarterPack({uri: string, isClip?: bool})
  | @as("groupchat") GroupChat({uri: string, code: string})

type starterPack = {@as("type") kind: [#starterpack], uri: string, isClip?: bool}
type groupChat = {@as("type") kind: [#groupchat], uri: string, code: string}
type pack = {uri: string, isClip?: bool}

type dispatcher = ReactState.dispatcher<option<t>>

let stateContext = React.createContext((None: option<t>))
ReactState.setContextDisplayName(stateContext, "ActiveLandingStateContext")
let setContext = React.createContext(ReactState.asDispatcher((_: option<t>) => ()))
ReactState.setContextDisplayName(setContext, "ActiveLandingSetContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children: React.element}

@react.componentWithProps
let make = ({children}: props) => {
  let (state, setState) = ReactState.useOptionalDispatchState()
  <StateProvider value=state>
    <SetProvider value=setState>{children}</SetProvider>
  </StateProvider>
}

let \"Provider" = make

let useActiveLanding = () => React.useContext(stateContext)
let useSetActiveLanding = () => React.useContext(setContext)

// Preserve the actual landing record after the matching tag has proved the
// view, rather than constructing a new record for every subscriber.
external asStarterPack: t => starterPack = "%identity"
external asGroupChat: t => groupChat = "%identity"

let useActiveStarterPack = () =>
  switch useActiveLanding() {
  | Some(StarterPack(_) as landing) => Some(asStarterPack(landing))
  | _ => None
  }

@module("#/logger") @scope("logger") external debug: string => unit = "debug"

let useSetActiveStarterPack = () => {
  let setLanding = useSetActiveLanding()
  // The landing-entry effect depends on this stable callback in production.
  React.useCallback1((pack: option<pack>) =>
    switch pack {
    | None => ReactState.dispatchValue(setLanding)(None)
    | Some(pack) =>
      ReactState.dispatchUpdate(setLanding)(current => {
        switch current {
        | Some(GroupChat(_)) => debug("[landing] Replacing groupchat landing with starterpack")
        | _ => ()
        }
        let {uri, ?isClip} = pack
        Some(
          switch isClip {
          | Some(isClip) => StarterPack({uri, isClip})
          | None => StarterPack({uri: uri})
          },
        )
      })
    }
  , [setLanding])
}

let useActiveGroupChatJoinRequest = () =>
  switch useActiveLanding() {
  | Some(GroupChat(_) as landing) => Some(asGroupChat(landing))
  | _ => None
  }
