type categoryKey = [
  | #childSafety
  | #violencePhysicalHarm
  | #sexualAdultContent
  | #harassmentHate
  | #misleading
  | #ruleBreaking
  | #selfHarm
  | #other
]

type reportOption = {title: string, reason: string}
type category = {key: categoryKey, title: string, description: string, options: array<reportOption>}
type options = {categories: array<category>, getCategory: categoryKey => category}

type reasonKey = [
  | #reasonAppeal
  | #reasonMisleadingSpam
  | #reasonMisleadingScam
  | #reasonMisleadingBot
  | #reasonMisleadingImpersonation
  | #reasonMisleadingElections
  | #reasonMisleadingOther
  | #reasonSexualUnlabeled
  | #reasonSexualAbuseContent
  | #reasonSexualNCII
  | #reasonSexualDeepfake
  | #reasonSexualAnimal
  | #reasonSexualOther
  | #reasonHarassmentTroll
  | #reasonHarassmentTargeted
  | #reasonHarassmentHateSpeech
  | #reasonHarassmentDoxxing
  | #reasonHarassmentOther
  | #reasonViolenceAnimal
  | #reasonViolenceThreats
  | #reasonViolenceGraphicContent
  | #reasonViolenceGlorification
  | #reasonViolenceExtremistContent
  | #reasonViolenceTrafficking
  | #reasonViolenceOther
  | #reasonChildSafetyCSAM
  | #reasonChildSafetyGroom
  | #reasonChildSafetyPrivacy
  | #reasonChildSafetyHarassment
  | #reasonChildSafetyOther
  | #reasonSelfHarmContent
  | #reasonSelfHarmED
  | #reasonSelfHarmStunts
  | #reasonSelfHarmSubstances
  | #reasonSelfHarmOther
  | #reasonRuleSiteSecurity
  | #reasonRuleProhibitedSales
  | #reasonRuleBanEvasion
  | #reasonRuleOther
  | #reasonOther
]

let reasonValue: reasonKey => string
let useReportOptions: unit => options
