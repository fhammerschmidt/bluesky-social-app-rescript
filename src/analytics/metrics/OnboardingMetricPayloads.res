type interestsNextPressed = {selectedInterests: array<string>, selectedInterestsLength: float}

type suggestedAccountsTabPressed = {tab: string}

type suggestedAccountsFollowAllPressed = {tab: string, numAccounts: float}

type suggestedAccountsNextPressed = {selectedAccountsLength: float, skipped: bool}

type algoFeedsNextPressed = {
  selectedPrimaryFeeds: array<string>,
  selectedPrimaryFeedsLength: float,
  selectedSecondaryFeeds: array<string>,
  selectedSecondaryFeedsLength: float,
}

type topicalFeedsNextPressed = {selectedFeeds: array<string>, selectedFeedsLength: float}

type finishedNextPressed = {
  usedStarterPack: bool,
  starterPackName?: string,
  starterPackCreator?: string,
  starterPackUri?: string,
  profilesFollowed: float,
  feedsPinned: float,
}

type finishedAvatarResult = {avatarResult: [#default | #created | #uploaded]}

type contactsNextPressed = {matchCount: float, followCount: float, dismissedMatchCount: float}
