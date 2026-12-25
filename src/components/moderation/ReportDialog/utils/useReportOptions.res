module Lingui = Bindings.Lingui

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

type reasonDefinition = {value: string}
type reasonDefinitions

@module("#/lexicons") @scope(("tools", "ozone", "report"))
external definitions: reasonDefinitions = "defs"

@get_index external reasonDefinition: (reasonDefinitions, reasonKey) => reasonDefinition = ""
let reasonValue = key => reasonDefinition(definitions, key).value

let useReportOptions = () => {
  let {translate: l} = Lingui.useLingui()
  React.useMemo1(() => {
    let categories: dict<category> = dict{
      "misleading": {
        key: #misleading,
        title: l(Lingui.msgTag`Misleading`),
        description: l(Lingui.msgTag`Spam or other inauthentic behavior or deception`),
        options: [
          {
            title: l(Lingui.msgTag`Spam`),
            reason: reasonValue(#reasonMisleadingSpam),
          },
          {
            title: l(Lingui.msgTag`Scam`),
            reason: reasonValue(#reasonMisleadingScam),
          },
          {
            title: l(Lingui.msgTag`Fake account or bot`),
            reason: reasonValue(#reasonMisleadingBot),
          },
          {
            title: l(Lingui.msgTag`Impersonation`),
            reason: reasonValue(#reasonMisleadingImpersonation),
          },
          {
            title: l(Lingui.msgTag`False information about elections`),
            reason: reasonValue(#reasonMisleadingElections),
          },
          {
            title: l(Lingui.msgTag`Other misleading content`),
            reason: reasonValue(#reasonMisleadingOther),
          },
        ],
      },
      "sexualAdultContent": {
        key: #sexualAdultContent,
        title: l(Lingui.msgTag`Adult content`),
        description: l(Lingui.msgTag`Unlabeled, abusive, or non-consensual adult content`),
        options: [
          {
            title: l(Lingui.msgTag`Unlabeled adult content`),
            reason: reasonValue(#reasonSexualUnlabeled),
          },
          {
            title: l(Lingui.msgTag`Adult sexual abuse content`),
            reason: reasonValue(#reasonSexualAbuseContent),
          },
          {
            title: l(Lingui.msgTag`Non-consensual intimate imagery`),
            reason: reasonValue(#reasonSexualNCII),
          },
          {
            title: l(Lingui.msgTag`Deepfake adult content`),
            reason: reasonValue(#reasonSexualDeepfake),
          },
          {
            title: l(Lingui.msgTag`Animal sexual abuse`),
            reason: reasonValue(#reasonSexualAnimal),
          },
          {
            title: l(Lingui.msgTag`Other sexual violence content`),
            reason: reasonValue(#reasonSexualOther),
          },
        ],
      },
      "harassmentHate": {
        key: #harassmentHate,
        title: l(Lingui.msgTag`Harassment or hate`),
        description: l(Lingui.msgTag`Abusive or discriminatory behavior`),
        options: [
          {
            title: l(Lingui.msgTag`Trolling`),
            reason: reasonValue(#reasonHarassmentTroll),
          },
          {
            title: l(Lingui.msgTag`Targeted harassment`),
            reason: reasonValue(#reasonHarassmentTargeted),
          },
          {
            title: l(Lingui.msgTag`Hate speech`),
            reason: reasonValue(#reasonHarassmentHateSpeech),
          },
          {
            title: l(Lingui.msgTag`Doxxing`),
            reason: reasonValue(#reasonHarassmentDoxxing),
          },
          {
            title: l(Lingui.msgTag`Other harassing or hateful content`),
            reason: reasonValue(#reasonHarassmentOther),
          },
        ],
      },
      "violencePhysicalHarm": {
        key: #violencePhysicalHarm,
        title: l(Lingui.msgTag`Violence`),
        description: l(Lingui.msgTag`Violent or threatening content`),
        options: [
          {
            title: l(Lingui.msgTag`Animal welfare`),
            reason: reasonValue(#reasonViolenceAnimal),
          },
          {
            title: l(Lingui.msgTag`Threats or incitement`),
            reason: reasonValue(#reasonViolenceThreats),
          },
          {
            title: l(Lingui.msgTag`Graphic violent content`),
            reason: reasonValue(#reasonViolenceGraphicContent),
          },
          {
            title: l(Lingui.msgTag`Glorification of violence`),
            reason: reasonValue(#reasonViolenceGlorification),
          },
          {
            title: l(Lingui.msgTag`Extremist content`),
            reason: reasonValue(#reasonViolenceExtremistContent),
          },
          {
            title: l(Lingui.msgTag`Human trafficking`),
            reason: reasonValue(#reasonViolenceTrafficking),
          },
          {
            title: l(Lingui.msgTag`Other violent content`),
            reason: reasonValue(#reasonViolenceOther),
          },
        ],
      },
      "childSafety": {
        key: #childSafety,
        title: l(Lingui.msgTag`Child safety`),
        description: l(Lingui.msgTag`Harming or endangering minors`),
        options: [
          {
            title: l(Lingui.msgTag`Child Sexual Abuse Material (CSAM)`),
            reason: reasonValue(#reasonChildSafetyCSAM),
          },
          {
            title: l(Lingui.msgTag`Grooming or predatory behavior`),
            reason: reasonValue(#reasonChildSafetyGroom),
          },
          {
            title: l(Lingui.msgTag`Privacy violation of a minor`),
            reason: reasonValue(#reasonChildSafetyPrivacy),
          },
          {
            title: l(Lingui.msgTag`Minor harassment or bullying`),
            reason: reasonValue(#reasonChildSafetyHarassment),
          },
          {
            title: l(Lingui.msgTag`Other child safety issue`),
            reason: reasonValue(#reasonChildSafetyOther),
          },
        ],
      },
      "selfHarm": {
        key: #selfHarm,
        title: l(Lingui.msgTag`Self-harm or dangerous behaviors`),
        description: l(Lingui.msgTag`Harmful or high-risk activities`),
        options: [
          {
            title: l(Lingui.msgTag`Content promoting or depicting self-harm`),
            reason: reasonValue(#reasonSelfHarmContent),
          },
          {
            title: l(Lingui.msgTag`Eating disorders`),
            reason: reasonValue(#reasonSelfHarmED),
          },
          {
            title: l(Lingui.msgTag`Dangerous challenges or activities`),
            reason: reasonValue(#reasonSelfHarmStunts),
          },
          {
            title: l(Lingui.msgTag`Dangerous substances or drug abuse`),
            reason: reasonValue(#reasonSelfHarmSubstances),
          },
          {
            title: l(Lingui.msgTag`Other dangerous content`),
            reason: reasonValue(#reasonSelfHarmOther),
          },
        ],
      },
      "ruleBreaking": {
        key: #ruleBreaking,
        title: l(Lingui.msgTag`Breaking site rules`),
        description: l(Lingui.msgTag`Banned activities or security violations`),
        options: [
          {
            title: l(Lingui.msgTag`Hacking or system attacks`),
            reason: reasonValue(#reasonRuleSiteSecurity),
          },
          {
            title: l(Lingui.msgTag`Promoting or selling prohibited items or services`),
            reason: reasonValue(#reasonRuleProhibitedSales),
          },
          {
            title: l(Lingui.msgTag`Banned user returning`),
            reason: reasonValue(#reasonRuleBanEvasion),
          },
          {
            title: l(Lingui.msgTag`Other network rule-breaking`),
            reason: reasonValue(#reasonRuleOther),
          },
        ],
      },
      "other": {
        key: #other,
        title: l(Lingui.msgTag`Other`),
        description: l(Lingui.msgTag`An issue not included in these options`),
        options: [
          {
            title: l(Lingui.msgTag`Other`),
            reason: reasonValue(#reasonOther),
          },
        ],
      },
    }

    {
      categories: Dict.valuesToArray(categories),
      getCategory: key => Dict.getUnsafe(categories, key :> string),
    }
  }, [l])
}
