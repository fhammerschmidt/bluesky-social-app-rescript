type status
type activeStatus = private status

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
let asActive: status => option<activeStatus>
