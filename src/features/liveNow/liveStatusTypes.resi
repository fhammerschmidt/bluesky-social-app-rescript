type status
type activeStatus = private status

type embedView = {
  @as("external") externalData: {uri: string, title: string, thumb: Nullable.t<string>},
}

@get external isActive: status => bool = "isActive"
@get external record: status => unknown = "record"
@get external expiresAtNullable: status => Nullable.t<string> = "expiresAt"
@get external activeEmbed: activeStatus => embedView = "embed"
let asActive: status => option<activeStatus>
