// Canonical SDK status identity shared by the state hook and both live dialogs.
type status
type activeStatus = status

type embedView = {
  @as("external") externalData: {uri: string, title: string, thumb: Nullable.t<string>},
}

@get external isActive: status => bool = "isActive"
@get external isDisabled: status => bool = "isDisabled"
@get external uri: status => Nullable.t<string> = "uri"
@get external cid: status => Nullable.t<string> = "cid"
@get external record: status => unknown = "record"
@get external expiresAtNullable: status => Nullable.t<string> = "expiresAt"
@get external activeEmbed: activeStatus => embedView = "embed"
// The state hook sets isActive only after validating the external embed.
let asActive = status => isActive(status) ? Some(status) : None
