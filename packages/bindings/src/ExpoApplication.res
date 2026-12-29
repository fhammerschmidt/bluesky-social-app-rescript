// Android occasionally exposes the build number as a number rather than the declared string.
@unboxed
type buildVersion = Text(string) | Number(float) | @as(null) Null | @as(undefined) Undefined

@module("expo-application") external nativeBuildVersion: buildVersion = "nativeBuildVersion"

@module("expo-application") external applicationId: Nullable.t<string> = "applicationId"
