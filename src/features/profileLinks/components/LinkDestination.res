module Style = NativeStyle
type props = {url: string}

// Keep the real domain visually prominent even if the title is misleading.
let make = React.component(({url}: props) => {
  let t = RescriptUi.useTheme()
  let host = ref(url)
  let rest = ref("")
  try {
    let parsed = Url.make(url)
    host.contents = parsed->Url.hostname->String.replaceRegExp(/^www\./, "")
    rest.contents = parsed->Url.pathname->String.replaceRegExp(/\/$/, "") ++ parsed->Url.search
  } catch {
  | _ => ()
  }
  <RescriptUi.Text
    numberOfLines=2.
    style={Style.Array([
      RescriptUi.textMd,
      RescriptUi.leadingSnug,
      Style.Object(t.atoms.text_contrast_medium),
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        RescriptUi.fontSemiBold,
        Style.Object(t.atoms.text),
      ])}
    >
      {React.string(host.contents)}
    </RescriptUi.Text>
    {React.string(rest.contents)}
  </RescriptUi.Text>
})

let \"LinkDestination" = make
