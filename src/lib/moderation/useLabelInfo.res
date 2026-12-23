module Lingui = Bindings.Lingui
module Strings = UseGlobalLabelStrings

type label = {val: string, src: string, uri: string}

type definition = {
  identifier: string,
  definedBy: Nullable.t<string>,
  severity: string,
  blurs: string,
  locales: array<Strings.strings>,
}

type creator = {did: string, handle: string, displayName?: string, avatar?: string}
type labeler = {creator: creator}
type labelDefinitions = {labelDefs: dict<array<definition>>, labelers: array<labeler>}

type labelInfo = {
  label: label,
  def: definition,
  strings: Strings.strings,
  labeler: option<labeler>,
}

type fallbackDefinition = {
  identifier: string,
  severity: [#none],
  blurs: [#none],
  defaultSetting: [#ignore],
  locales: array<Strings.strings>,
}

@module("#/state/preferences")
external useLabelDefinitions: unit => labelDefinitions = "useLabelDefinitions"

@module("@bsky/sdk/moderation") external labels: dict<definition> = "LABELS"

@module("@bsky/sdk/moderation")
external interpretLabelValueDefinition: (fallbackDefinition, string) => definition =
  "interpretLabelValueDefinition"

@module("bcp-47-match") external basicFilter: (string, string) => array<string> = "basicFilter"
@get external locale: Lingui.i18n => string = "locale"
@get_index external atKey: (dict<'a>, string) => Nullable.t<'a> = ""
@get_index external stringAtKey: (Strings.globalLabelStrings, string) => Strings.strings = ""
@val @scope("Reflect") external hasKey: (Strings.globalLabelStrings, string) => bool = "has"
@get external lang: Strings.strings => string = "lang"
@get_index external first: (array<Strings.strings>, int) => Nullable.t<Strings.strings> = ""

let getDefinition = (labelDefs: dict<array<definition>>, label: label) => {
  let custom = if label.val->String.startsWith("!") {
    None
  } else {
    labelDefs
    ->atKey(label.src)
    ->Nullable.toOption
    ->Option.flatMap(definitions =>
      definitions->Array.find((def: definition) =>
        def.identifier == label.val && def.definedBy === Nullable.make(label.src)
      )
    )
  }
  switch custom {
  | Some(def) => def
  | None =>
    switch labels->atKey(label.val) {
    | Nullable.Value(def) => def
    | _ =>
      interpretLabelValueDefinition(
        {
          identifier: label.val,
          severity: #none,
          blurs: #none,
          defaultSetting: #ignore,
          locales: [],
        },
        label.src,
      )
    }
  }
}

let getLabelStrings = (locale, globals, def: definition) => {
  let fallback = () => {
    Strings.lang: locale,
    name: def.identifier,
    description: `Labeled "${def.identifier}"`,
  }
  if !Bindings.JsValue.isTruthy(def.definedBy) {
    globals->hasKey(def.identifier) ? globals->stringAtKey(def.identifier) : fallback()
  } else {
    switch def.locales->Array.find(strings =>
      basicFilter(locale, strings->lang)->Array.length > 0
    ) {
    | Some(strings) => strings
    | None =>
      switch def.locales->first(0) {
      | Nullable.Value(strings) => strings
      | _ => fallback()
      }
    }
  }
}

let useLabelInfo = label => {
  let i18n = Lingui.useLingui().i18n
  let {labelDefs, labelers} = useLabelDefinitions()
  let globals = Strings.useGlobalLabelStrings()
  let def = getDefinition(labelDefs, label)
  {
    label,
    def,
    strings: getLabelStrings(i18n->locale, globals, def),
    labeler: labelers->Array.find(labeler => label.src == labeler.creator.did),
  }
}
