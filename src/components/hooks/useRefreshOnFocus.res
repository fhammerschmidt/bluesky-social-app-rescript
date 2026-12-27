let useRefreshOnFocus = refetch => {
  let firstTime = React.useRef(true)
  ReactNavigation.useFocusEffect(React.useCallback1(() => {
      if firstTime.current {
        firstTime.current = false
      } else {
        refetch()->ignore
      }
    }, [refetch]))
}
