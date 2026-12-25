let useCurrentAppIcon = () => {
  let sets = UseAppIconSets.useAppIconSets()
  let (currentAppIcon, setCurrentAppIcon) = DynamicAppIcon.useIconState(() =>
    DynamicAppIcon.getAppIcon()
  )
  ReactNavigation.useFocusEffect(
    React.useCallback0(() => setCurrentAppIcon(DynamicAppIcon.getAppIcon())),
  )
  React.useMemo2(() => {
    let matches = icon =>
      switch currentAppIcon {
      | DynamicAppIcon.Name(name) => icon.AppIconTypes.id == name
      | Failed => false
      }
    switch sets.defaults->Array.find(matches) {
    | Some(icon) => icon
    | None =>
      switch sets.core->Array.find(matches) {
      | Some(icon) => icon
      | None => sets.defaults->Array.getUnsafe(0)
      }
    }
  }, (sets, currentAppIcon))
}
