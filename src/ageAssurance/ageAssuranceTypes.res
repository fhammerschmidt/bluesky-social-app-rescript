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

let \"AgeAssuranceAccess": accessValues = {unknown: #unknown, none: #none, safe: #safe, full: #full}

let \"AgeAssuranceStatus": statusValues = {
  unknown: #unknown,
  pending: #pending,
  assured: #assured,
  blocked: #blocked,
}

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

// The legacy enum objects are exported to JS; read their current property values.
@get_index external statusAt: (statusValues, string) => status = ""
@get_index external accessAt: (accessValues, string) => access = ""

let parseStatusFromString = raw =>
  switch raw {
  | "unknown" => statusAt(\"AgeAssuranceStatus", "Unknown")
  | "pending" => statusAt(\"AgeAssuranceStatus", "Pending")
  | "assured" => statusAt(\"AgeAssuranceStatus", "Assured")
  | "blocked" => statusAt(\"AgeAssuranceStatus", "Blocked")
  | _ =>
    AgeAssuranceLogger.error(
      AgeAssuranceLogger.logger,
      `parseStatusFromString: unknown status value: ${raw}`,
    )->ignore
    statusAt(\"AgeAssuranceStatus", "Unknown")
  }

let parseAccessFromString = raw =>
  switch raw {
  | "unknown" => accessAt(\"AgeAssuranceAccess", "Unknown")
  | "none" => accessAt(\"AgeAssuranceAccess", "None")
  | "safe" => accessAt(\"AgeAssuranceAccess", "Safe")
  | "full" => accessAt(\"AgeAssuranceAccess", "Full")
  | _ =>
    AgeAssuranceLogger.error(
      AgeAssuranceLogger.logger,
      `parseAccessFromString: unknown access value: ${raw}`,
    )->ignore
    accessAt(\"AgeAssuranceAccess", "Full")
  }
