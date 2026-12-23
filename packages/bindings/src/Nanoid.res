@module("nanoid/non-secure") external nonSecure: unit => string = "nanoid"

@module("nanoid/non-secure") external nonSecureWithSize: int => string = "nanoid"
