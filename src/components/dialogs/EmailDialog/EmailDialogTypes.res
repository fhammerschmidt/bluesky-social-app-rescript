type verifyConfig = {
  instructions?: array<React.element>,
  onVerify?: unit => unit,
  onCloseWithoutVerifying?: unit => unit,
}

@tag("id")
type screen =
  | @as("Update") Update({})
  | @as("Verify") Verify({...verifyConfig})
  | @as("VerificationReminder") VerificationReminder({})
  | @as("Manage2FA") Manage2FA({})

type screenIds = {
  @as("Update") update: [#Update],
  @as("Verify") verify: [#Verify],
  @as("VerificationReminder") verificationReminder: [#VerificationReminder],
  @as("Manage2FA") manage2FA: [#Manage2FA],
}

let \"ScreenID" = {
  update: #Update,
  verify: #Verify,
  verificationReminder: #VerificationReminder,
  manage2FA: #Manage2FA,
}
