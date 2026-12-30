type id = Catalog.id
type content = Catalog.content
type associatedField = Catalog.associatedField
type associated
type iosConfig = Catalog.iosConfig
type androidConfig = Catalog.androidConfig
type platform = Catalog.platform

let platforms = Catalog.\"SHARE_PLATFORMS"
let getPlatform = Catalog.getSharePlatform

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@get external associated: ProfileModeration.view => Nullable.t<associated> = "associated"
@get_index external associatedValue: (associated, associatedField) => unknown = ""
