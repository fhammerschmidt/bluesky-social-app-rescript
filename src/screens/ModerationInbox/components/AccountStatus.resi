type status = [#good | #warning | #atRisk]

type props = {
  status: status,
  enforcement?: AccountData.accountEnforcement,
  hasActiveStrikes?: bool,
  autoOpen?: bool,
  onAutoOpen?: unit => unit,
}

let \"AccountStatus": React.component<props>
let make: React.component<props>
