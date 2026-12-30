type addUser = {starterPack?: string}

type removeUser = {starterPack?: string, context?: [#"opt-out"]}

type share = {
  starterPack: string,
  shareType: [#link | #qrcode],
  qrShareType?: [#save | #copy | #share],
}

type followAll = {
  logContext: [#StarterPackProfilesList | #Onboarding],
  starterPack: string,
  count: float,
  recId?: string,
  position?: float,
}

type suggestionSeen = {
  logContext: [#Explore | #Onboarding],
  starterPack: string,
  recId: string,
  position: float,
}

type suggestionPress = {logContext: [#Explore], starterPack: string, recId: string, position: float}

type optOut = {starterPack: string, action: [#optOut | #undo]}

type create = {setName: bool, setDescription: bool, profilesCount: float, feedsCount: float}

type convertToList = {starterPack: string, memberCount: float}

type starterPack = {starterPack: string}
