@module("@atproto/common-web") @scope("TID") external nextString: unit => string = "nextStr"

type t
@module("@atproto/common-web") @scope("TID") external next: unit => t = "next"
@send external toString: t => string = "toString"
