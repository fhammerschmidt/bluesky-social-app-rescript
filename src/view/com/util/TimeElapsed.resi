type elapsed = {timeElapsed: string}

type props = {
  timestamp: string,
  children: elapsed => React.element,
  timeToString?: (Lingui.i18n, string) => string,
}

let \"TimeElapsed": React.component<props>
let make: React.component<props>
