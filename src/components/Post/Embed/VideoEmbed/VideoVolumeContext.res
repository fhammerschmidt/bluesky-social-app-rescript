module BoolUpdate = Bindings.ReactState.BoolUpdate
module FloatUpdate = Bindings.ReactState.FloatUpdate

type value = {
  muted: bool,
  setMuted: BoolUpdate.update => unit,
  volume: float,
  setVolume: FloatUpdate.update => unit,
}

let context: React.Context.t<Null.t<value>> = React.createContext(Null.null)
Bindings.ReactState.setContextDisplayName(context, "VideoVolumeContext")

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children: React.element}

let \"Provider" = React.component(({children}: props) => {
  let (muted, setMuted) = BoolUpdate.useState(true)
  let (volume, setVolume) = FloatUpdate.useState(1.)
  let value = React.useMemo4(
    () => Null.Value({muted, setMuted, volume, setVolume}),
    (muted, setMuted, volume, setVolume),
  )
  <ContextProvider value>{children}</ContextProvider>
})

let useVideoVolumeState = () =>
  switch React.useContext(context) {
  | Null.Value(value) => (value.volume, value.setVolume)
  | Null =>
    JsError.throwWithMessage("useVideoVolumeState must be used within a VideoVolumeProvider")
  }

let useVideoMuteState = () =>
  switch React.useContext(context) {
  | Null.Value(value) => (value.muted, value.setMuted)
  | Null => JsError.throwWithMessage("useVideoMuteState must be used within a VideoVolumeProvider")
  }
