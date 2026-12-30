module Profile = ProfileModeration

type strongRef = {uri: string, cid: string}
type label = {src: string, uri: string, val: string, cts: string, cid?: string, neg?: bool}

type externalView = {
  uri: string,
  title: string,
  description: string,
  associatedRefs: option<array<strongRef>>,
  associatedProfiles: option<array<Profile.view>>,
  labels: option<array<label>>,
}

type mutedWord = SdkModerationTypes.mutedWord
type mutedWordMatch
type prefs = {mutedWords: array<mutedWord>, hiddenPosts: Nullable.t<array<string>>}
@get external userDid: Profile.options => option<string> = "userDid"
@get external prefs: Profile.options => prefs = "prefs"

type muteWordParams = {
  mutedWords: array<mutedWord>,
  text: string,
  facets: Nullable.t<array<SdkRichText.facet>>,
  outlineTags: Nullable.t<array<string>>,
  languages: Nullable.t<array<string>>,
  actor: option<Profile.view>,
}

@module("@bsky/sdk/moderation")
external matchMuteWords: muteWordParams => option<array<mutedWordMatch>> = "matchMuteWords"

@send
external addMutedWord: (Profile.decision, option<array<mutedWordMatch>>) => unit = "addMutedWord"

@send external addHidden: (Profile.decision, bool) => unit = "addHidden"

@module("@bsky/sdk/moderation")
external moderateExternalView: (externalView, Profile.options) => Profile.decision =
  "moderateExternalView"

// Copy the complete SDK-owned profile, including unknown enumerable fields and
// symbols, while only replacing the discriminator. Projections stay private.
module BasicProfile: {
  let fromView: Profile.view => Profile.view
} = {
  external fields: Profile.view => dict<unknown> = "%identity"
  external profileFromFields: dict<unknown> => Profile.view = "%identity"

  let fromView = profile =>
    profileFromFields(
      dict{...fields(profile), "$type": JsValue.toUnknown("app.bsky.actor.defs#profileViewBasic")},
    )
}

@get external postLabels: RescriptAtproto.PostView.t => Nullable.t<array<label>> = "labels"

@get external feedLabels: RescriptAtproto.FeedView.t => Nullable.t<array<label>> = "labels"
@get external listLabels: RescriptAtproto.Graph.listView => Nullable.t<array<label>> = "labels"

@get
external starterPackLabels: RescriptAtproto.StarterPackView.t<Profile.view> => Nullable.t<
  array<label>,
> = "labels"

@module("@bsky/sdk/moderation") @new
external makeDecision: unit => Profile.decision = "ModerationDecision"

@send external setDid: (Profile.decision, string) => unit = "setDid"
@send external setIsMe: (Profile.decision, bool) => unit = "setIsMe"
@send external addLabel: (Profile.decision, [#content], label, Profile.options) => unit = "addLabel"

type statusView = {
  uri: option<string>,
  cid: option<string>,
  isDisabled: option<bool>,
  labels: Nullable.t<array<label>>,
}

@get external profileStatus: Profile.view => Nullable.t<statusView> = "status"

type labelPreference = SdkModerationTypes.labelPreference
type prefsLabeler = SdkModerationTypes.prefsLabeler
type fullPrefs = SdkModerationTypes.fullPrefs

@module("@bsky/sdk/moderation")
external defaultLabelSettings: dict<labelPreference> = "DEFAULT_LABEL_SETTINGS"

@module("@bsky/sdk/moderation")
external interpretLabelValueDefinitions: Profile.labeler => array<
  SdkModerationTypes.interpretedLabelDefinition,
> = "interpretLabelValueDefinitions"

type labelBlur = [#content | #media | #none]
type labelSeverity = [#alert | #inform | #none]
type labelLocale = {lang: string, name: string, description: string}

type labelValueDefinition = {
  identifier: string,
  blurs: labelBlur,
  severity: labelSeverity,
  defaultSetting: labelPreference,
  locales: array<labelLocale>,
}

@module("@bsky/sdk/moderation")
external interpretLabelValueDefinition: (
  labelValueDefinition,
  string,
) => SdkModerationTypes.interpretedLabelDefinition = "interpretLabelValueDefinition"

@module("@bsky/sdk/moderation")
external labels: dict<SdkModerationTypes.interpretedLabelDefinition> = "LABELS"

@get external configurable: SdkModerationTypes.interpretedLabelDefinition => bool = "configurable"
@get external flags: SdkModerationTypes.interpretedLabelDefinition => array<string> = "flags"
