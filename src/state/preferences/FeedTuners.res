type tuner
type followedReplies = {userDid: string}
type feedViewPrefs = {hideReposts: bool, hideReplies: bool, hideQuotePosts: bool}
type prefs = {feedViewPrefs: feedViewPrefs}
type query = {data: option<prefs>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/lib/api/feed-manip") @scope("FeedTuner") external removeReposts: tuner = "removeReposts"

@module("#/lib/api/feed-manip") @scope("FeedTuner")
external preferredLangOnly: array<string> => tuner = "preferredLangOnly"

@module("#/lib/api/feed-manip") @scope("FeedTuner")
external removeMutedThreads: tuner = "removeMutedThreads"

@module("#/lib/api/feed-manip") @scope("FeedTuner") external removeOrphans: tuner = "removeOrphans"
@module("#/lib/api/feed-manip") @scope("FeedTuner") external removeReplies: tuner = "removeReplies"

@module("#/lib/api/feed-manip") @scope("FeedTuner")
external followedRepliesOnly: followedReplies => tuner = "followedRepliesOnly"

@module("#/lib/api/feed-manip") @scope("FeedTuner")
external removeQuotePosts: tuner = "removeQuotePosts"

@module("#/lib/api/feed-manip") @scope("FeedTuner") external dedupThreads: tuner = "dedupThreads"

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
      [removeReposts]
    } else if String.startsWith(feedDesc, "feedgen") {
      [preferredLangOnly(contentLanguages), removeMutedThreads]
    } else if feedDesc === "following" || String.startsWith(feedDesc, "list") {
      let tuners = [removeOrphans]
      if hideReposts === Some(true) {
        tuners->Array.push(removeReposts)->ignore
      }
      if hideReplies === Some(true) {
        tuners->Array.push(removeReplies)->ignore
      } else {
        tuners->Array.push(followedRepliesOnly({userDid: userDid->Option.getOr("")}))->ignore
      }
      if hideQuotePosts === Some(true) {
        tuners->Array.push(removeQuotePosts)->ignore
      }
      tuners->Array.push(dedupThreads)->ignore
      tuners->Array.push(removeMutedThreads)->ignore
      tuners
    } else {
      []
    }
  }, (feedDesc, userDid, hideReposts, hideReplies, hideQuotePosts, contentLanguages))
}
