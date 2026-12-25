type importInput = {token: string, contacts: array<string>}

type importResult = {
  matchesAndContactIndexes: array<RescriptAtproto.ContactMatch.t<ProfileModeration.view>>,
}

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external importContacts: RescriptAtproto.Client.method<importInput, importResult> = "importContacts"

type uploadResult = {blob: Nullable.t<RescriptAtproto.BlobRef.t>}

@module("#/lib/api")
external uploadBlob: (RescriptAtproto.Client.t, string, string) => promise<uploadResult> =
  "uploadBlob"

type debugError = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logDebug: (string, debugError) => unit = "debug"

@module("#/alf")
external iosAccess: option<ExpoContacts.accessPrivileges> => option<ExpoContacts.accessPrivileges> =
  "ios"

type permissionDenied

@module("./PermissionDeniedError") @new
external permissionDenied: unit => permissionDenied = "PermissionDeniedError"

@module("./PermissionDeniedError")
external isPermissionDenied: JsPromise.reason => bool = "isPermissionDenied"

// Used only after a truthy blob check, retaining the native raw property read.
@get external requiredBlob: uploadResult => RescriptAtproto.BlobRef.t = "blob"
