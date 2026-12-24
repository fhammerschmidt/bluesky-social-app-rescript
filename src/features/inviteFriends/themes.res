// Each theme has independently mutable light/dark variant objects, just as in
// the existing table. The QR/halo/border/handle colors keep their raw shape.
type key = [#dawn | #sunlight | #day | #dusk | #twilight | #night]

type variant = {
  qrPrimary: string,
  gradientFrom: string,
  gradientTo: string,
  shadowColor: string,
  handleColor: string,
}

type theme = {key: key, swatch: string, light: variant, dark: variant}
let \"INVITE_THEME_KEYS": array<key> = [#dawn, #sunlight, #day, #dusk, #twilight, #night]

let makeTheme = (key, swatch, gradientFrom, gradientTo, shadowColor): theme => {
  let variant = (): variant => {
    qrPrimary: swatch,
    gradientFrom,
    gradientTo,
    shadowColor,
    handleColor: "#ffffff",
  }
  {key, swatch, light: variant(), dark: variant()}
}

let \"INVITE_THEMES": dict<theme> = dict{
  "dawn": makeTheme(#dawn, "#ff6dbe", "#a8ccff", "#ff6dbe", "#ff6dbe"),
  "sunlight": makeTheme(#sunlight, "#ff8159", "#ffc785", "#ff8159", "#ff8159"),
  "day": makeTheme(#day, "#006aff", "#006aff", "#75afff", "#006aff"),
  "dusk": makeTheme(#dusk, "#f88f47", "#f88f47", "#b15aa2", "#f88f47"),
  "twilight": makeTheme(#twilight, "#8b60f7", "#8ec1ff", "#8b60f7", "#8b60f7"),
  "night": makeTheme(#night, "#0048ad", "#0048ad", "#001533", "#001533"),
}

@get_index external lookup: (dict<theme>, string) => Nullable.t<theme> = ""

let getInviteTheme = (key: key) =>
  switch lookup(\"INVITE_THEMES", key :> string) {
  | Nullable.Value(theme) => theme
  | _ => \"INVITE_THEMES"->Dict.getUnsafe("day")
  }
