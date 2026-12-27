type label = {val: string, src: string, uri: string}

type definition = {
  identifier: string,
  definedBy: Nullable.t<string>,
  severity: string,
  blurs: string,
  locales: array<UseGlobalLabelStrings.strings>,
}

type creator = {did: string, handle: string, displayName?: string, avatar?: string}
type labeler = {creator: creator}
type labelDefinitions = {labelDefs: dict<array<definition>>, labelers: array<labeler>}

type labelInfo = {
  label: label,
  def: definition,
  strings: UseGlobalLabelStrings.strings,
  labeler: option<labeler>,
}

@module("#/state/preferences/PreferenceProviders")
external useLabelDefinitions: unit => labelDefinitions = "useLabelDefinitions"

@get external locale: Lingui.i18n => string = "locale"
let getDefinition: (dict<array<definition>>, label) => definition

let getLabelStrings: (
  string,
  UseGlobalLabelStrings.globalLabelStrings,
  definition,
) => UseGlobalLabelStrings.strings

let useLabelInfo: label => labelInfo
