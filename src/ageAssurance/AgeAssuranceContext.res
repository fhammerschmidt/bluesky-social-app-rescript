module Types = AgeAssuranceTypes

type context = {
  @as("Access") accessValues: Types.accessValues,
  @as("Status") statusValues: Types.statusValues,
  state: Types.state,
  flags: Types.flags,
}

let ageAssuranceStateContext = React.createContext({
  accessValues: Types.\"AgeAssuranceAccess",
  statusValues: Types.\"AgeAssuranceStatus",
  state: {
    lastInitiatedAt: ?None,
    status: Types.\"AgeAssuranceStatus".unknown,
    access: Types.\"AgeAssuranceAccess".full,
  },
  flags: {
    isAgeRestricted: false,
    adultContentDisabled: false,
    chatDisabled: false,
    groupChatDisabled: false,
    hasDeclaredAge: false,
    isDeclaredUnderAdultAge: false,
    isOverRegionMinAccessAge: false,
    isOverAppMinAccessAge: false,
    allowsDeviceVerification: false,
    hasSharedDeviceSignals: false,
  },
})

// The public hook is the preferred entry point over the lower-level server data.
let useAgeAssurance = () => React.useContext(ageAssuranceStateContext)

module StateProvider = {
  let make = React.Context.provider(ageAssuranceStateContext)
}
