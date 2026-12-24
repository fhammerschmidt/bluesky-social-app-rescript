// The invite-friends card is native-only.
type props = {
  variant: Themes.variant,
  shareUrl: string,
  handle: string,
  avatarUri?: string,
  captureRef: Bindings.ReactRef.t<Bindings.ViewShot.instance>,
}

let \"ThemedQrCard" = React.component((_props: props) => React.null)
