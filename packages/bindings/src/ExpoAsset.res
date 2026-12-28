type asset
type resolved = {uri: string}
@module("expo-asset") @scope("Asset") external fromModule: asset => resolved = "fromModule"
