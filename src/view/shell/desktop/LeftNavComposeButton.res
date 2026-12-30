module Navigation = ReactNavigation
module Style = NativeStyle

@react.component
let make = (~minimal) => {
  let {currentAccount} = SessionContexts.useSession()
  let navigation = Navigation.useNavigation()
  let {openComposer} = UseOpenComposer.useOpenComposer()
  let {translate} = Lingui.useLingui()
  let (isFetchingHandle, setIsFetchingHandle) = ReactState.useBoolState(false)
  let fetchHandle = HandleQueries.useFetchHandle()
  let getProfileHandle = async () => {
    let currentRoute =
      Navigation.getStateOptional(navigation)
      ->Option.flatMap(Navigation.stateRoutesOptional)
      ->Option.flatMap(routes => routes[Array.length(routes) - 1])
    switch currentRoute {
    | Some(route) if Navigation.routeName(route) === "Profile" =>
      let handle = NavigationRoutes.profileParams(route).name
      let handle = if String.startsWith(handle, "did:") {
        setIsFetchingHandle(true)
        let handle = try {Some(await fetchHandle(handle))} catch {
        | _ => None
        }
        setIsFetchingHandle(false)
        handle
      } else {
        Some(handle)
      }
      switch handle {
      | Some(handle)
        if handle !== "" &&
        !Handles.isInvalidHandle(handle) &&
        currentAccount->Option.map(account => account.handle) !== Some(handle) =>
        Some(handle)
      | _ => None
      }
    | _ => None
    }
  }
  let onPressCompose = async () =>
    openComposer({mention: ?await getProfileHandle(), logContext: #Fab})
  let {container, button} = ComposeButtonLayout.getComposeButtonLayout({
    minimal,
    isNative: AppEnv.isNative,
  })
  <NativeView style=container>
    <Button
      disabled=isFetchingHandle
      label={translate(Lingui.msgTag`Compose new post`)}
      onPress={_ => onPressCompose()->ignore}
      size=#large
      color=#primary
      style=button
    >
      <Button.Icon
        icon={SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded"} size={minimal ? #lg : #sm}
      />
      {!minimal
        ? <Button.Text>
            {Lingui.trans(Lingui.msg({message: "New post", context: "action"}))}
          </Button.Text>
        : ReactElements.falseNode}
    </Button>
  </NativeView>
}
