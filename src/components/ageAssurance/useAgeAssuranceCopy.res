type copy = {notice: string, banner: string, chatsInfoText: string}

let useAgeAssuranceCopy = () => {
  let {translate} = Lingui.useLingui()
  let aa = AgeAssuranceUi.useAgeAssurance()
  let hasCompletedFlow = aa.state.status == aa.status.assured
  React.useMemo2(() => {
    notice: hasCompletedFlow
      ? translate(
          Lingui.msgTag`You have completed the Age Assurance process, but based on the results, we cannot be sure that you are 18 years of age or older. Due to laws in your region, certain features on Bluesky must remain restricted until you're able to verify you're an adult.`,
        )
      : translate(
          Lingui.msgTag`Due to laws in your region, certain features on Bluesky are currently restricted until you're able to verify you're an adult.`,
        ),
    banner: translate(
      Lingui.msgTag`The laws in your region require you to verify you're an adult to access certain features. Tap to learn more.`,
    ),
    chatsInfoText: translate(
      Lingui.msgTag`Don't worry! All existing messages and settings are saved and will be available after you verify you're an adult.`,
    ),
  }, (translate, hasCompletedFlow))
}
