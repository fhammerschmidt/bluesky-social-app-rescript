let appRouter = RouteMatcher.make(
  dict{
    "Home": RouteMatcher.Many(["/", "/download"]),
    "Search": RouteMatcher.Single("/search"),
    "Atmosphere": RouteMatcher.Single("/atmosphere"),
    "AtmosphereActivityList": RouteMatcher.Single("/atmosphere/activity"),
    "Feeds": RouteMatcher.Single("/feeds"),
    "Notifications": RouteMatcher.Single("/notifications"),
    "NotificationsActivityList": RouteMatcher.Single("/notifications/activity"),
    "LegacyNotificationSettings": RouteMatcher.Single("/notifications/settings"),
    "Settings": RouteMatcher.Single("/settings"),
    "Lists": RouteMatcher.Single("/lists"),
    // moderation
    "Moderation": RouteMatcher.Single("/moderation"),
    "ModerationInbox": RouteMatcher.Single("/moderation/inbox"),
    "ModerationInboxSettings": RouteMatcher.Single("/moderation/inbox/settings"),
    "ModerationInboxReportDetails": RouteMatcher.Single(
      "/moderation/inbox/report/:moderationService/:id",
    ),
    "ModerationInboxNoticeDetails": RouteMatcher.Single("/moderation/inbox/notice/details"),
    "ModerationModlists": RouteMatcher.Single("/moderation/modlists"),
    "ModerationMutedAccounts": RouteMatcher.Single("/moderation/muted-accounts"),
    "ModerationBlockedAccounts": RouteMatcher.Single("/moderation/blocked-accounts"),
    "ModerationInteractionSettings": RouteMatcher.Single("/moderation/interaction-settings"),
    "ModerationVerificationSettings": RouteMatcher.Single("/moderation/verification-settings"),
    // profiles, threads, lists
    "Profile": RouteMatcher.Many(["/profile/:name", "/profile/:name/rss"]),
    "ProfileFollowers": RouteMatcher.Single("/profile/:name/followers"),
    "ProfileFollows": RouteMatcher.Single("/profile/:name/follows"),
    "ProfileKnownFollowers": RouteMatcher.Single("/profile/:name/known-followers"),
    "ProfileSearch": RouteMatcher.Single("/profile/:name/search"),
    "ProfileList": RouteMatcher.Single("/profile/:name/lists/:rkey"),
    "PostThread": RouteMatcher.Single("/profile/:name/post/:rkey"),
    "PostLikedBy": RouteMatcher.Single("/profile/:name/post/:rkey/liked-by"),
    "PostRepostedBy": RouteMatcher.Single("/profile/:name/post/:rkey/reposted-by"),
    "PostQuotes": RouteMatcher.Single("/profile/:name/post/:rkey/quotes"),
    "PostImage": RouteMatcher.Single("/profile/:name/post/:rkey/image"),
    "PostEditHistory": RouteMatcher.Single("/profile/:name/post/:rkey/edit-history"),
    "CustomFeed": RouteMatcher.Single("/profile/:name/feed/:rkey"),
    "CustomFeedLikedBy": RouteMatcher.Single("/profile/:name/feed/:rkey/liked-by"),
    "ProfileLabelerLikedBy": RouteMatcher.Single("/profile/:name/labeler/liked-by"),
    // debug
    "Debug": RouteMatcher.Single("/sys/debug"),
    "DebugMod": RouteMatcher.Single("/sys/debug-mod"),
    "Log": RouteMatcher.Single("/sys/log"),
    // invite friends
    "InviteScanner": RouteMatcher.Single("/invite/scan"),
    // settings
    "LanguageSettings": RouteMatcher.Single("/settings/language"),
    "AppPasswords": RouteMatcher.Single("/settings/app-passwords"),
    "PreferencesFollowingFeed": RouteMatcher.Single("/settings/following-feed"),
    "PreferencesThreads": RouteMatcher.Single("/settings/threads"),
    "PreferencesExternalEmbeds": RouteMatcher.Single("/settings/external-embeds"),
    "AccessibilitySettings": RouteMatcher.Single("/settings/accessibility"),
    "AppearanceSettings": RouteMatcher.Single("/settings/appearance"),
    "BetaFeaturesSettings": RouteMatcher.Single("/settings/beta-features"),
    "SavedFeeds": RouteMatcher.Single("/settings/saved-feeds"),
    "AccountSettings": RouteMatcher.Single("/settings/account"),
    "AutomationLabelSettings": RouteMatcher.Single("/settings/automation-label"),
    "PrivacyAndSecuritySettings": RouteMatcher.Single("/settings/privacy-and-security"),
    "ActivityPrivacySettings": RouteMatcher.Single("/settings/privacy-and-security/activity"),
    "ContentAndMediaSettings": RouteMatcher.Single("/settings/content-and-media"),
    "InterestsSettings": RouteMatcher.Single("/settings/interests"),
    "AboutSettings": RouteMatcher.Single("/settings/about"),
    "AppIconSettings": RouteMatcher.Single("/settings/app-icon"),
    "NotificationSettings": RouteMatcher.Single("/settings/notifications"),
    "ActivityNotificationSettings": RouteMatcher.Single("/settings/notifications/activity"),
    "FindContactsSettings": RouteMatcher.Single("/settings/find-contacts"),
    // support
    "Support": RouteMatcher.Single("/support"),
    "PrivacyPolicy": RouteMatcher.Single("/support/privacy"),
    "TermsOfService": RouteMatcher.Single("/support/tos"),
    "CommunityGuidelines": RouteMatcher.Single("/support/community-guidelines"),
    "CopyrightPolicy": RouteMatcher.Single("/support/copyright"),
    // hashtags
    "Hashtag": RouteMatcher.Single("/hashtag/:tag"),
    "TopicFeed": RouteMatcher.Many(["/topic", "/topics", "/topic/:legacyTopic"]),
    // DMs
    "Messages": RouteMatcher.Single("/messages"),
    "MessagesSettings": RouteMatcher.Single("/messages/settings"),
    "MessagesInbox": RouteMatcher.Single("/messages/inbox"),
    "MessagesConversation": RouteMatcher.Single("/messages/:conversation"),
    "MessagesConversationSettings": RouteMatcher.Single("/messages/:conversation/settings"),
    "MessagesJoinRequests": RouteMatcher.Single("/messages/:conversation/requests"),
    // Starter Packs
    "Start": RouteMatcher.Single("/start/:name/:rkey"),
    "StarterPackEdit": RouteMatcher.Single("/starter-pack/edit/:rkey"),
    "StarterPack": RouteMatcher.Single("/starter-pack/:name/:rkey"),
    "StarterPackShort": RouteMatcher.Single("/starter-pack-short/:code"),
    "StarterPackWizard": RouteMatcher.Single("/starter-pack/create"),
    "VideoFeed": RouteMatcher.Single("/video-feed"),
    "Bookmarks": RouteMatcher.Single("/saved"),
    "FindContactsFlow": RouteMatcher.Single("/find-contacts"),
  },
)

type router = {
  matchName: string => option<RouteMatcher.route>,
  matchPath: string => (string, RouteMatcher.params),
}

let router: router = {
  matchName: name => RouteMatcher.matchName(appRouter, name),
  matchPath: path => {
    let (name, params) = RouteMatcher.matchPath(appRouter, path)
    if name !== "TopicFeed" {
      (name, params)
    } else {
      let legacyTopic = params->Dict.get("legacyTopic")
      let topic = params->Dict.get("topic")
      let topicParams = JsObject.omitBabelRestDict(params, ["legacyTopic", "topic"])
      switch (legacyTopic, topic, topicParams->Dict.get("value")) {
      | (Some(legacy), _, _) =>
        try {
          topicParams->Dict.set("value", decodeURIComponent(legacy))
          (name, topicParams)
        } catch {
        | _ => ("NotFound", dict{})
        }
      | (None, Some(topic), None) =>
        topicParams->Dict.set("value", topic)
        (name, topicParams)
      | _ => (name, topicParams)
      }
    }
  },
}
