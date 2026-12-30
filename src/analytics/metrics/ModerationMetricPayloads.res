type moderationChangeLabelPreference = {preference: string}

type moderationSubscribedToList = {listType: [#mute | #block]}

type moderationInboxView = {tab: [#reports | #account]}

type moderationInboxFilter = {
  tab: [#reports | #account],
  filter: [#all | #pending | #resolved | #unread],
}

type moderationInboxViewAccountStatus = {status: [#good | #warning | #atRisk]}

type moderationInboxStartAppeal = {@as("type") type_?: string}

type botLabelToggle = {state: [#add | #remove]}

type contentVisibilityAlgorithmicRecommendationsChange = {hide: bool}
