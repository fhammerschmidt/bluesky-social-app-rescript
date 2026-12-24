module Lingui = Bindings.Lingui

/** Validate a raw status record with the existing lexicon schema. */
let getValidLiveStatusRecord = record =>
  switch LexiconBindings.asMatch(LexiconBindings.liveStatusRecord, record) {
  | Nullable.Value(record) => Null.make(record)
  | _ => Null.null
  }

/** Extract the external URI, or an empty string when absent/invalid. */
let getLiveLinkFromStatusRecord = record =>
  switch getValidLiveStatusRecord(record) {
  | Null.Value(record) =>
    switch LexiconBindings.asType(LexiconBindings.externalStatusEmbed, record.embed) {
    | Nullable.Value(embed) => embed.externalData.uri
    | _ => ""
    }
  | Null => ""
  }

let displayDuration = (i18n, durationInMinutes) => {
  let roundedDurationInMinutes = Math.round(durationInMinutes)
  let hours = Math.floor(roundedDurationInMinutes /. 60.)
  let minutes = Float.mod(roundedDurationInMinutes, 60.)
  let minutesString =
    i18n->Lingui.translate(Lingui.plural(minutes, {one: "# minute", other: "# minutes"}))
  if hours > 0. {
    i18n->Lingui.translate(
      minutes > 0.
        ? Lingui.plural(hours, {one: `# hour ${minutesString}`, other: `# hours ${minutesString}`})
        : Lingui.plural(hours, {one: "# hour", other: "# hours"}),
    )
  } else {
    minutesString
  }
}

let serviceUrlToNameMap = dict{
  "twitch.tv": "Twitch",
  "youtube.com": "YouTube",
  "nba.com": "NBA",
  "nba.smart.link": "nba.smart.link",
  "espn.com": "ESPN",
  "stream.place": "Streamplace",
  "skylight.social": "Skylight",
  "bluecast.app": "Bluecast",
  "substack.com": "Substack",
  "beehiiv.com": "Beehiiv",
}

type serviceNames = {names: array<string>, formatted: string}

let getLiveServiceNames = domains => {
  let names =
    domains
    ->Set.values
    ->IteratorObject.asIterable
    ->Array.fromIterable
    ->Array.map(domain =>
      switch serviceUrlToNameMap->Dict.get(domain) {
      | Some(name) if Bindings.JsValue.isTruthy(name) => name
      | _ => domain
      }
    )
    ->Set.fromArray
    ->Set.toArray
  {names, formatted: names->Array.join(", ")}
}

let getLiveNowHost = url =>
  url->Bindings.Url.make->Bindings.Url.hostname->String.replaceRegExp(/\.$/, "")

/** Match the exact host or a label suffix, including below registrable domains. */
let isAllowedLiveNowHost = (host, allowedHosts) => {
  let rec loop = candidate =>
    if allowedHosts->Set.has(candidate) {
      true
    } else {
      let dot = candidate->String.indexOf(".")
      if dot == -1 {
        false
      } else {
        loop(candidate->String.slice(~start=dot + 1))
      }
    }
  loop(host)
}

/**
 * Called per render while scrolling. Stay on Date.parse/Date.now primitives;
 * invalid dates produce NaN and the comparison returns false.
 */
let isStatusStillActive = timeStr =>
  switch timeStr {
  | Some(value) if Bindings.JsValue.isTruthy(value) => Bindings.JsDate.parse(value) > Date.now()
  | _ => false
  }
