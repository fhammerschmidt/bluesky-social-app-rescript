let useGoBack = onGoBack => {
  let navigation = ReactNavigation.useNavigation()
  () => {
    onGoBack->Option.forEach(callback => callback()->ignore)
    if ReactNavigation.canGoBack(navigation) {
      ReactNavigation.goBack(navigation)
    } else {
      ReactNavigation.dispatch(
        navigation,
        NavigationActions.getHomeNavigationAction(Some(ReactNavigation.getState(navigation)), None),
      )
    }
  }
}
