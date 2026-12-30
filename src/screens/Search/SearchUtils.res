type params = dict<string>
type result = {query: string, params: params}

let matches = (text, regex) =>
  text->String.match(regex)->Option.getOr([])->Array.map(Option.getUnsafe)

let parseSearchQuery = rawQuery => {
  let base = ref(rawQuery)
  let rawLiterals = matches(rawQuery, /[^:\w\d]".+?"/gi)
  for literal of Array.asIterable(rawLiterals) {
    base.contents = base.contents->String.replace(literal->String.trim, "")
  }
  let rawParams = matches(base.contents, /[a-z]+:[a-z-\.@\d:"]+/gi)
  for param of Array.asIterable(rawParams) {
    base.contents = base.contents->String.replace(param, "")
  }
  let params = dict{}
  for param of Array.asIterable(rawParams) {
    let parts = param->String.split(":")
    let name = parts->Array.getUnsafe(0)
    // Dates can contain additional colons.
    let value = parts->Array.slice(~start=1)->Array.join(":")->String.replaceRegExp(/"/g, "")
    params->Dict.set(name, value)
  }
  let literals = rawLiterals->Array.map(String.trim)
  {
    query: [base.contents->String.trim, literals->Array.join(" ")]
    ->Array.filter(JsValue.isTruthy)
    ->Array.join(" "),
    params,
  }
}
