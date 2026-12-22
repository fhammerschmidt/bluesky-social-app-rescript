@val @scope("Array") external isArray: unknown => bool = "isArray"
@get_index external get: (unknown, string) => unknown = ""
@val @scope("JSON") external stringify: unknown => string = "stringify"
