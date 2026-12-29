let \"DMCA_LINK" = "https://bsky.social/about/support/copyright"
let \"SUPPORT_PAGE" = "https://bsky.social/about/support"
let \"NCII_FORM" = "https://forms.bsky.app/f/ncii"

let \"REPORT_MOD_TOOL_NAME" = if AppEnv.isIos {
  `bsky-app/ios/${JsValue.toString(ExpoApplication.applicationId)}`
} else if AppEnv.isAndroid {
  `bsky-app/android/${JsValue.toString(ExpoApplication.applicationId)}`
} else if AppEnv.isWeb {
  `bsky-web/${BrowserLocation.hostname}`
} else {
  "bsky"
}

let \"NEW_TO_OLD_REASON_MAPPING": dict<string> = dict{}

type legacyReasonKey = [
  | #reasonAppeal
  | #reasonOther
  | #reasonViolation
  | #reasonSexual
  | #reasonRude
  | #reasonMisleading
  | #reasonSpam
]

type reasonDefinition = {value: string}
type reasonDefinitions

@module("#/lexicons") @scope(("com", "atproto", "moderation"))
external legacyDefinitions: reasonDefinitions = "defs"

@get_index external legacyDefinition: (reasonDefinitions, legacyReasonKey) => reasonDefinition = ""
let legacy = key => legacyDefinition(legacyDefinitions, key).value

// Ozone reason types retain their original legacy fallback mapping.
let \"NEW_TO_OLD_REASONS_MAP" =
  [
    (UseReportOptions.reasonValue(#reasonAppeal), legacy(#reasonAppeal)),
    (UseReportOptions.reasonValue(#reasonOther), legacy(#reasonOther)),
    (UseReportOptions.reasonValue(#reasonViolenceAnimal), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceThreats), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceGraphicContent), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceGlorification), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceExtremistContent), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceTrafficking), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonViolenceOther), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSexualAbuseContent), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonSexualNCII), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonSexualDeepfake), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonSexualAnimal), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonSexualUnlabeled), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonSexualOther), legacy(#reasonSexual)),
    (UseReportOptions.reasonValue(#reasonChildSafetyCSAM), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonChildSafetyGroom), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonChildSafetyPrivacy), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonChildSafetyHarassment), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonChildSafetyOther), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonHarassmentTroll), legacy(#reasonRude)),
    (UseReportOptions.reasonValue(#reasonHarassmentTargeted), legacy(#reasonRude)),
    (UseReportOptions.reasonValue(#reasonHarassmentHateSpeech), legacy(#reasonRude)),
    (UseReportOptions.reasonValue(#reasonHarassmentDoxxing), legacy(#reasonRude)),
    (UseReportOptions.reasonValue(#reasonHarassmentOther), legacy(#reasonRude)),
    (UseReportOptions.reasonValue(#reasonMisleadingBot), legacy(#reasonMisleading)),
    (UseReportOptions.reasonValue(#reasonMisleadingImpersonation), legacy(#reasonMisleading)),
    (UseReportOptions.reasonValue(#reasonMisleadingSpam), legacy(#reasonSpam)),
    (UseReportOptions.reasonValue(#reasonMisleadingScam), legacy(#reasonMisleading)),
    (UseReportOptions.reasonValue(#reasonMisleadingElections), legacy(#reasonMisleading)),
    (UseReportOptions.reasonValue(#reasonMisleadingOther), legacy(#reasonMisleading)),
    (UseReportOptions.reasonValue(#reasonRuleSiteSecurity), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonRuleProhibitedSales), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonRuleBanEvasion), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonRuleOther), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSelfHarmContent), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSelfHarmED), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSelfHarmStunts), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSelfHarmSubstances), legacy(#reasonViolation)),
    (UseReportOptions.reasonValue(#reasonSelfHarmOther), legacy(#reasonViolation)),
  ]->JsObject.fromEntries

let \"OLD_TO_NEW_REASONS_MAP" =
  [
    (legacy(#reasonSpam), [UseReportOptions.reasonValue(#reasonMisleadingSpam)]),
    (legacy(#reasonViolation), [UseReportOptions.reasonValue(#reasonRuleOther)]),
    (legacy(#reasonMisleading), [UseReportOptions.reasonValue(#reasonMisleadingOther)]),
    (legacy(#reasonSexual), [UseReportOptions.reasonValue(#reasonSexualUnlabeled)]),
    (legacy(#reasonRude), [UseReportOptions.reasonValue(#reasonHarassmentOther)]),
    (legacy(#reasonOther), [UseReportOptions.reasonValue(#reasonOther)]),
    (legacy(#reasonAppeal), [UseReportOptions.reasonValue(#reasonAppeal)]),
  ]->JsObject.fromEntries

let \"OTHER_REPORT_REASONS" =
  [
    UseReportOptions.reasonValue(#reasonViolenceOther),
    UseReportOptions.reasonValue(#reasonSexualOther),
    UseReportOptions.reasonValue(#reasonChildSafetyOther),
    UseReportOptions.reasonValue(#reasonHarassmentOther),
    UseReportOptions.reasonValue(#reasonMisleadingOther),
    UseReportOptions.reasonValue(#reasonRuleOther),
    UseReportOptions.reasonValue(#reasonSelfHarmOther),
    UseReportOptions.reasonValue(#reasonOther),
  ]->Set.fromArray

let \"BSKY_LABELER_ONLY_REPORT_REASONS" =
  [
    UseReportOptions.reasonValue(#reasonChildSafetyCSAM),
    UseReportOptions.reasonValue(#reasonChildSafetyGroom),
    UseReportOptions.reasonValue(#reasonChildSafetyOther),
    UseReportOptions.reasonValue(#reasonViolenceExtremistContent),
  ]->Set.fromArray

let \"BSKY_LABELER_ONLY_SUBJECT_TYPES" =
  ["convoMessage", "convo", "status", "profileLink"]->Set.fromArray
