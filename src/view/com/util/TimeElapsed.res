module Lingui = Bindings.Lingui

type elapsed = {timeElapsed: string}

type props = {
  timestamp: string,
  children: elapsed => React.element,
  timeToString?: (Lingui.i18n, string) => string,
}

@module("#/state/shell") external useTickEveryMinute: unit => float = "useTickEveryMinute"
// These primitive state values use React's direct setter rather than an updater.
@module("react") external useTickState: float => (float, float => unit) = "useState"
@module("react") external useStringState: string => (string, string => unit) = "useState"

@module("react")
external useLazyStringState: (unit => string) => (string, string => unit) = "useState"

let \"TimeElapsed" = React.component((props: props) => {
  let {timestamp, children, ?timeToString} = props
  let {i18n} = Lingui.useLingui()
  let ago = UseTimeAgo.useGetTimeAgo(None)
  let tick = useTickEveryMinute()
  let calculate = () =>
    switch timeToString {
    | Some(format) => format(i18n, timestamp)
    | None => ago(UseTimeAgo.Text(timestamp), UseTimeAgo.Number(tick), Nullable.undefined)
    }
  let (timeElapsed, setTimeAgo) = useLazyStringState(calculate)
  let (prevTick, setPrevTick) = useTickState(tick)
  let (prevTimestamp, setPrevTimestamp) = useStringState(timestamp)
  if prevTick != tick || prevTimestamp != timestamp {
    setPrevTick(tick)
    setPrevTimestamp(timestamp)
    setTimeAgo(calculate())
  }
  children({timeElapsed: timeElapsed})
})

let make = \"TimeElapsed"
