type access = [#unknown | #none | #safe | #full]
type status = [#unknown | #pending | #assured | #blocked]

type accessValues = {
  @as("Unknown") unknown: access,
  @as("None") none: access,
  @as("Safe") safe: access,
  @as("Full") full: access,
}

type statusValues = {
  @as("Unknown") unknown: status,
  @as("Pending") pending: status,
  @as("Assured") assured: status,
  @as("Blocked") blocked: status,
}

let \"AgeAssuranceAccess": accessValues
let \"AgeAssuranceStatus": statusValues

type metadata = {
  accountCreatedAt?: string,
  declaredAge?: float,
  assuredAge?: float,
  birthdate: option<string>,
}

type state = {
  lastInitiatedAt?: string,
  status: status,
  access: access,
  isLoading?: bool,
  error?: [#config | #"account-data"],
}

type flags = {
  isAgeRestricted: bool,
  adultContentDisabled: bool,
  chatDisabled: bool,
  groupChatDisabled: bool,
  hasDeclaredAge: bool,
  isDeclaredUnderAdultAge: bool,
  isOverRegionMinAccessAge: bool,
  isOverAppMinAccessAge: bool,
  allowsDeviceVerification: bool,
  hasSharedDeviceSignals: bool,
}

let parseStatusFromString: string => status
let parseAccessFromString: string => access
