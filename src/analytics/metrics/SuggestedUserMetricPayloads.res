type followContext = [
  | #Explore
  | #DiscoverInterstitial
  | #ProfileInterstitial
  | #ProfileHeader
  | #Onboarding
  | #SeeMoreSuggestedUsers
  | #ProgressGuide
]

type pressContext = [
  | #Explore
  | #DiscoverInterstitial
  | #ProfileInterstitial
  | #ProfileHeader
  | #Onboarding
  | #SeeMoreSuggestedUsers
]

type seenContext = [
  | #Explore
  | #DiscoverInterstitial
  | #ProfileInterstitial
  | #ProfileHeader
  | #Onboarding
  | #SeeMoreSuggestedUsers
  | #ProgressGuide
]

type seeMoreContext = [
  | #Explore
  | #DiscoverInterstitial
  | #ProfileInterstitial
  | #ProfileHeader
  | #Onboarding
]

type dismissContext = [#DiscoverInterstitial | #ProfileInterstitial | #ProfileHeader]

type follow = {
  logContext: followContext,
  location: [#Card | #Profile | #FollowAll],
  recSource?: [#Search],
  recId?: string,
  position: float,
  suggestedDid: string,
  category: Null.t<string>,
}

type press = {
  logContext: pressContext,
  recId?: string,
  position: float,
  suggestedDid: string,
  category: Null.t<string>,
}

type seen = {
  logContext: seenContext,
  recSource?: [#Search],
  recId?: string,
  position: float,
  suggestedDid: string,
  category: Null.t<string>,
}

type seeMore = {logContext: seeMoreContext, recId?: string}

type dismiss = {logContext: dismissContext, position: float, suggestedDid: string, recId?: string}
