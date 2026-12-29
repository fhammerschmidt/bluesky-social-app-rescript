type asset
type resolved = {uri: string}
@module("expo-asset") @scope("Asset") external fromModule: asset => resolved = "fromModule"

@val external requireAsset: string => asset = "require"
@send external download: resolved => promise<resolved> = "downloadAsync"
@get external localUri: resolved => Nullable.t<string> = "localUri"
