type tuner = FeedTuner.tunerFn
type feedViewPrefs = {hideReposts: bool, hideReplies: bool, hideQuotePosts: bool}
type prefs = {feedViewPrefs: feedViewPrefs}
type query = {data: option<prefs>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

let useFeedTuners = feedDesc => {
  let {contentLanguages} = LanguagePreferences.useLanguagePrefs()
  let {data: preferences} = usePreferencesQuery()
  let {currentAccount} = SessionAccount.useSession()
  let userDid = currentAccount->Option.map(account => account.did)
  let hideReposts = preferences->Option.map(p => p.feedViewPrefs.hideReposts)
  let hideReplies = preferences->Option.map(p => p.feedViewPrefs.hideReplies)
  let hideQuotePosts = preferences->Option.map(p => p.feedViewPrefs.hideQuotePosts)
  React.useMemo6(() => {
    if (
      String.startsWith(feedDesc, "author") &&
      (String.endsWith(feedDesc, "|posts_with_replies") ||
      String.endsWith(feedDesc, "|posts_and_replies_only"))
    ) {
      [FeedTuner.removeReposts]
    } else if String.startsWith(feedDesc, "feedgen") {
      [FeedTuner.preferredLangOnly(contentLanguages), FeedTuner.removeMutedThreads]
    } else if feedDesc === "following" || String.startsWith(feedDesc, "list") {
      let tuners = [FeedTuner.removeOrphans]
      if hideReposts === Some(true) {
        tuners->Array.push(FeedTuner.removeReposts)->ignore
      }
      if hideReplies === Some(true) {
        tuners->Array.push(FeedTuner.removeReplies)->ignore
      } else {
        tuners->Array.push(FeedTuner.followedRepliesOnly(userDid->Option.getOr("")))->ignore
      }
      if hideQuotePosts === Some(true) {
        tuners->Array.push(FeedTuner.removeQuotePosts)->ignore
      }
      tuners->Array.push(FeedTuner.dedupThreads)->ignore
      tuners->Array.push(FeedTuner.removeMutedThreads)->ignore
      tuners
    } else {
      []
    }
  }, (feedDesc, userDid, hideReposts, hideReplies, hideQuotePosts, contentLanguages))
}
