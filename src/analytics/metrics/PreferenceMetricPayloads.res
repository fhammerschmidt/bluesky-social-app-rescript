type activitySubscriptionEnable = {setting: [#posts | #posts_and_replies]}

type activityPreferenceChangeChannels = {name: string, push: bool, list?: bool}

type activityPreferenceChangeFilter = {name: string, value: string}

type appQrCardSeen = {context: [#post | #profile]}

type appQrCardStoreRedirect = {context: [#post | #profile], store: [#appStore | #playStore]}

type betaFeaturesToggle = {enabled: bool, betaFeatureKeys: array<string>}

type betaFeaturesFeedbackOpen = {betaFeatureKeys: array<string>}

type betaFeaturesFeedbackSubmit = {betaFeatureKeys: array<string>, feedbackLength: float}
