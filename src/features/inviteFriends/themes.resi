type key = [#dawn | #sunlight | #day | #dusk | #twilight | #night]

type variant = {
  qrPrimary: string,
  gradientFrom: string,
  gradientTo: string,
  shadowColor: string,
  handleColor: string,
}

type theme = {key: key, swatch: string, light: variant, dark: variant}
let \"INVITE_THEME_KEYS": array<key>
let \"INVITE_THEMES": dict<theme>
let getInviteTheme: key => theme
