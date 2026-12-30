module Style = NativeStyle
module Ui = RescriptUi

let content: Catalog.content = {
  url: "https://bsky.app/profile/bsky.app",
  title: "Post by @bsky.app on Bluesky",
}

type alternative = {label: string, url: string}
let enc = Url.encodeURIComponent

// These links are unconfirmed and retained solely for manual device QA.
let alternatives = [
  {
    label: "X web intent (/intent/tweet)",
    url: `https://x.com/intent/tweet?url=${enc(content.url)}`,
  },
  {label: "X web intent (/intent/post)", url: `https://x.com/intent/post?text=${enc(content.url)}`},
  {
    label: "Facebook sharer.php",
    url: `https://www.facebook.com/sharer/sharer.php?u=${enc(content.url)}`,
  },
  {label: "Messenger fb-messenger://share", url: `fb-messenger://share/?link=${enc(content.url)}`},
  {
    label: "Reddit /submit/ (trailing slash)",
    url: `https://www.reddit.com/submit/?url=${enc(content.url)}&title=${enc(content.title)}`,
  },
  {
    label: "Discord discord://send (unconfirmed)",
    url: `discord://send?message=${enc(content.url)}`,
  },
]

type method = Unsupported | Link | DirectShare | CopyAndOpen(string)

let describeMethod = (platform: Catalog.platform): method =>
  if AppEnv.isIos {
    switch platform.ios {
    | None => Unsupported
    | Some(config) if config.copyAndOpen->Option.getOr(false) =>
      CopyAndOpen(config.scheme->Option.getOr("undefined"))
    | Some(_) => Link
    }
  } else if AppEnv.isAndroid {
    switch platform.android {
    | None => Unsupported
    | Some(config) if config.directShare->Option.getOr(false) => DirectShare
    | Some(_) => Link
    }
  } else {
    Unsupported
  }

let methodLabel = method =>
  switch method {
  | Unsupported => "not supported"
  | Link => "link"
  | DirectShare => "direct share"
  | CopyAndOpen(scheme) => `copy & open ${scheme}://`
  }

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let (installed, setInstalled) = React.useState(() => None)
  let (results, setResults) = React.useState(() => dict{})
  let setResult = (key, result) =>
    setResults(prev => {
      let next = dict{...prev}
      next->Dict.set(key, result)
      next
    })
  let detect = async () => {
    let ids = await Detect.getInstalledSharePlatforms(Nullable.undefined)
    setInstalled(_ => Some(ids))
  }
  let openPlatform = NativeControl.createAwaitBranchGuard((id, ()) => Handled({
    run: () => Share.openSharePlatform(id, content, Nullable.undefined),
    onSuccess: ({Share.copiedLink: copiedLink}) =>
      setResult(id :> string, copiedLink ? "copied link, opened app" : "opened"),
    onFailure: reason => setResult(id :> string, `failed: ${JsPromise.errorMessage(reason)}`),
  }))
  let openAlternative = NativeControl.createAwaitBranchGuard((url, ()) => Handled({
    run: () => NativeApi.Linking.openURL(url),
    onSuccess: _ => setResult(url, "opened"),
    onFailure: reason => setResult(url, `failed: ${JsPromise.errorMessage(reason)}`),
  }))
  let captionStyle = Style.Array([Ui.textSm, Style.Object(theme.atoms.text_contrast_medium)])
  let rowStyle = Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])
  let statusStyle = Style.Array([
    Ui.flex1,
    Ui.textSm,
    Style.Object(theme.atoms.text_contrast_medium),
  ])
  let resultText = key =>
    switch results->Dict.get(key) {
    | Some(result) if result !== "" => ` · ${result}`
    | _ => ""
    }
  <NativeView style={Style.Array([Ui.gapMd])}>
    <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text5xl])}>
      {React.string("Share platforms")}
    </Typography.TextView>
    {if !AppEnv.isNative {
      <Typography.TextView style=captionStyle>{React.string("Native only.")}</Typography.TextView>
    } else {
      <>
        <Typography.TextView style=captionStyle>
          {React.string(
            `Detect, then open each app and check the link is filled in. Shares ${content.url}.`,
          )}
        </Typography.TextView>
        <Button
          label="Detect installed apps" size=#small color=#primary onPress={_ => detect()->ignore}
        >
          <Button.Text>{React.string("Detect installed apps")}</Button.Text>
        </Button>
        <NativeView style={Style.Array([Ui.gapSm])}>
          {Catalog.\"SHARE_PLATFORMS"
          ->Array.map(platform => {
            let method = describeMethod(platform)
            let supported = method !== Unsupported
            let status = switch installed {
            | None => "not checked"
            | Some(ids) => ids->Array.includes(platform.id) ? "installed" : "not detected"
            }
            let key = (platform.id :> string)
            <NativeView key style=rowStyle>
              <Button
                label={`Open ${platform.label}`}
                size=#small
                color=#secondary
                disabled={!supported}
                onPress={_ => openPlatform(platform.id, ())->ignore}
              >
                <Button.Text>{React.string(platform.label)}</Button.Text>
              </Button>
              <Typography.TextView style=statusStyle>
                {React.string(methodLabel(method))}
                {React.string(supported ? ` · ${status}` : "")}
                {React.string(resultText(key))}
              </Typography.TextView>
            </NativeView>
          })
          ->React.array}
        </NativeView>
        <Typography.TextView style={Style.Array([Ui.fontBold, Ui.text2xl])}>
          {React.string("Alternative links")}
        </Typography.TextView>
        <Typography.TextView style=captionStyle>
          {React.string("Unconfirmed links for apps that need a device check.")}
        </Typography.TextView>
        <NativeView style={Style.Array([Ui.gapSm])}>
          {alternatives
          ->Array.map(({label, url}) =>
            <NativeView key=url style=rowStyle>
              <Button
                label={`Open ${label}`}
                size=#small
                color=#secondary
                onPress={_ => openAlternative(url, ())->ignore}
              >
                <Button.Text>{React.string("Open")}</Button.Text>
              </Button>
              <Typography.TextView style=statusStyle>
                {React.string(label)}
                {React.string(resultText(url))}
              </Typography.TextView>
            </NativeView>
          )
          ->React.array}
        </NativeView>
      </>
    }}
  </NativeView>
}

let \"SharePlatforms" = make
