type source
external profileSubject: ProfileModeration.view => source = "%identity"
external postSubject: RescriptAtproto.PostView.t => source = "%identity"
type props = {subject: source}
let make: React.component<props>
let \"DebugFieldDisplay": React.component<props>
