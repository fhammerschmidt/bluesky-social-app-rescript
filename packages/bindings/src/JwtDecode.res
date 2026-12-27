@module("jwt-decode") external decode: string => unknown = "jwtDecode"
@get external expiry: unknown => unknown = "exp"
@get external scope: unknown => unknown = "scope"
