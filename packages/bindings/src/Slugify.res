type options = {lower: bool, strict: bool}
@module("slugify") external make: (string, options) => string = "default"
