@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let {logoutCurrentAccount} = AgeAssuranceScreenUi.useSessionApi()
  let {isFetching, refetch} = AgeAssuranceScreenUi.useOtherRequiredDataQuery()
  <AgeAssuranceScreenUi.LoadError
    icon=SvgIconEmoji.\"EmojiSad_Stroke2_Corner0_Rounded"
    title={translate(Lingui.msgTag`Unable to load your account`)}
    message={translate(
      Lingui.msgTag`We couldn't load your account settings. Check your internet connection and try again.`,
    )}
    onRetry={() => refetch()->ignore}
    isRetrying=isFetching
    secondaryAction={{
      label: translate(Lingui.msgTag`Sign out`),
      onPress: () => {
        if AppEnv.isWeb {
          BrowserNavigation.pushNullHistoryEntry("", "/")
        }
        logoutCurrentAccount(#AgeAssuranceDataUnavailableScreen)
      },
    }}
  />
}

let \"DataUnavailableScreen" = make
