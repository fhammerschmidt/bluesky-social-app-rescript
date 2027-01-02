module Registry = NavigationStack.Registry

// The React Navigation registry accepts heterogeneous screen components. Preserve
// their actual function identities rather than wrapping each screen.
@module("#/view/screens/NotFound")
external notFoundScreen: Registry.screenComponent = "NotFoundScreen"

@module("#/screens/Atmosphere/AtmosphereScreen")
external atmosphereScreen: Registry.screenComponent = "AtmosphereScreen"

@module("#/screens/Atmosphere/ActivityList/AtmosphereActivityList")
external atmosphereActivityListScreen: Registry.screenComponent = "AtmosphereActivityListScreen"

@module("#/view/screens/ListsScreen") external listsScreen: Registry.screenComponent = "ListsScreen"

@module("#/screens/Moderation/ModerationScreen")
external moderationScreen: Registry.screenComponent = "ModerationScreen"

@module("#/screens/ModerationInbox/ModerationInboxScreen")
external moderationInboxScreen: Registry.screenComponent = "ModerationInboxScreen"

@module("#/screens/ModerationInbox/ModerationInboxSettings")
external moderationInboxSettingsScreen: Registry.screenComponent = "ModerationInboxSettingsScreen"

@module("#/screens/ModerationInbox/Report")
external moderationInboxReportDetailsScreen: Registry.screenComponent =
  "ModerationInboxReportDetailsScreen"

@module("#/screens/ModerationInbox/Notice")
external moderationInboxNoticeDetailsScreen: Registry.screenComponent =
  "ModerationInboxNoticeDetailsScreen"

@module("#/view/screens/ModerationModlists")
external moderationModlistsScreen: Registry.screenComponent = "ModerationModlistsScreen"

@module("#/view/screens/ModerationAccounts")
external moderationMutedAccounts: Registry.screenComponent = "ModerationMutedAccounts"

@module("#/view/screens/ModerationAccounts")
external moderationBlockedAccounts: Registry.screenComponent = "ModerationBlockedAccounts"

@module("#/screens/ModerationInteractionSettings/ModerationInteractionSettingsScreen")
external moderationInteractionSettings: Registry.screenComponent = "Screen"

@module("#/screens/Moderation/VerificationSettings")
external moderationVerificationSettings: Registry.screenComponent = "Screen"

@module("#/screens/Settings/Settings")
external settingsScreen: Registry.screenComponent = "SettingsScreen"

@module("#/screens/Settings/LanguageSettings")
external languageSettingsScreen: Registry.screenComponent = "LanguageSettingsScreen"

@module("#/view/screens/Profile") external profileScreen: Registry.screenComponent = "ProfileScreen"

@module("#/screens/Profile/ProfileFollowersScreen")
external profileFollowersScreen: Registry.screenComponent = "ProfileFollowersScreen"

@module("#/screens/Profile/ProfileFollowsScreen")
external profileFollowsScreen: Registry.screenComponent = "ProfileFollowsScreen"

@module("#/screens/Profile/ProfileKnownFollowersScreen")
external profileKnownFollowersScreen: Registry.screenComponent = "ProfileKnownFollowersScreen"

@module("#/screens/ProfileList/ProfileListScreen")
external profileListScreen: Registry.screenComponent = "ProfileListScreen"

@module("#/screens/Profile/ProfileSearch")
external profileSearchScreen: Registry.screenComponent = "ProfileSearchScreen"

@module("#/view/screens/PostThreadScreen")
external postThreadScreen: Registry.screenComponent = "PostThreadScreen"

@module("#/features/postImage")
external postImageScreen: Registry.screenComponent = "PostImageScreen"

@module("#/screens/Post/PostLikedBy")
external postLikedByScreen: Registry.screenComponent = "PostLikedByScreen"

@module("#/screens/Post/PostRepostedBy")
external postRepostedByScreen: Registry.screenComponent = "PostRepostedByScreen"

@module("#/screens/Post/PostQuotes")
external postQuotesScreen: Registry.screenComponent = "PostQuotesScreen"

@module("#/screens/Post/PostEditHistory")
external postEditHistoryScreen: Registry.screenComponent = "PostEditHistoryScreen"

@module("#/screens/CustomFeed")
external customFeedScreen: Registry.screenComponent = "CustomFeedScreen"

@module("#/screens/CustomFeed/CustomFeedLikedBy")
external customFeedLikedByScreen: Registry.screenComponent = "CustomFeedLikedByScreen"

@module("#/screens/Profile/ProfileLabelerLikedBy")
external profileLabelerLikedByScreen: Registry.screenComponent = "ProfileLabelerLikedByScreen"

@module("#/view/screens/Storybook/StorybookScreen")
external storybookScreen: Registry.screenComponent = "StorybookScreen"

@module("#/view/screens/DebugMod/DebugModScreen")
external debugModScreen: Registry.screenComponent = "DebugModScreen"

@module("#/features/inviteFriends/InviteScannerScreen")
external inviteScannerScreen: Registry.screenComponent = "InviteScannerScreen"

@module("#/screens/E2E/SharedPreferencesTesterScreen")
external sharedPreferencesTesterScreen: Registry.screenComponent = "SharedPreferencesTesterScreen"

@module("#/screens/Log") external logScreen: Registry.screenComponent = "LogScreen"
@module("#/view/screens/Support") external supportScreen: Registry.screenComponent = "SupportScreen"

@module("#/view/screens/PrivacyPolicy")
external privacyPolicyScreen: Registry.screenComponent = "PrivacyPolicyScreen"

@module("#/view/screens/TermsOfService")
external termsOfServiceScreen: Registry.screenComponent = "TermsOfServiceScreen"

@module("#/view/screens/CommunityGuidelines")
external communityGuidelinesScreen: Registry.screenComponent = "CommunityGuidelinesScreen"

@module("#/view/screens/CopyrightPolicy")
external copyrightPolicyScreen: Registry.screenComponent = "CopyrightPolicyScreen"

@module("#/screens/Settings/AppPasswords")
external appPasswordsScreen: Registry.screenComponent = "AppPasswordsScreen"

@module("#/screens/SavedFeeds") external savedFeeds: Registry.screenComponent = "SavedFeeds"

@module("#/screens/Settings/FollowingFeedPreferences")
external followingFeedPreferencesScreen: Registry.screenComponent = "FollowingFeedPreferencesScreen"

@module("#/screens/Settings/ThreadPreferences")
external threadPreferencesScreen: Registry.screenComponent = "ThreadPreferencesScreen"

@module("#/screens/Settings/ExternalMediaPreferences")
external externalMediaPreferencesScreen: Registry.screenComponent = "ExternalMediaPreferencesScreen"

@module("#/screens/Settings/AccessibilitySettings")
external accessibilitySettingsScreen: Registry.screenComponent = "AccessibilitySettingsScreen"

@module("#/screens/Settings/AppearanceSettings")
external appearanceSettingsScreen: Registry.screenComponent = "AppearanceSettingsScreen"

@module("#/screens/Settings/AccountSettings")
external accountSettingsScreen: Registry.screenComponent = "AccountSettingsScreen"

@module("#/screens/Settings/BetaFeaturesSettings")
external betaFeaturesSettingsScreen: Registry.screenComponent = "BetaFeaturesSettingsScreen"

@module("#/screens/Settings/AutomationLabelSettings")
external automationLabelSettingsScreen: Registry.screenComponent = "AutomationLabelSettingsScreen"

@module("#/screens/Settings/PrivacyAndSecuritySettings")
external privacyAndSecuritySettingsScreen: Registry.screenComponent =
  "PrivacyAndSecuritySettingsScreen"

@module("#/screens/Settings/ActivityPrivacySettings")
external activityPrivacySettingsScreen: Registry.screenComponent = "ActivityPrivacySettingsScreen"

@module("#/screens/Settings/FindContactsSettings")
external findContactsSettingsScreen: Registry.screenComponent = "FindContactsSettingsScreen"

@module("#/screens/Settings/NotificationSettings")
external notificationSettingsScreen: Registry.screenComponent = "NotificationSettingsScreen"

@module("#/screens/Settings/NotificationSettings/ActivityNotificationSettings")
external activityNotificationSettingsScreen: Registry.screenComponent =
  "ActivityNotificationSettingsScreen"

@module("#/screens/Settings/ContentAndMediaSettings")
external contentAndMediaSettingsScreen: Registry.screenComponent = "ContentAndMediaSettingsScreen"

@module("#/screens/Settings/InterestsSettings")
external interestsSettingsScreen: Registry.screenComponent = "InterestsSettingsScreen"

@module("#/screens/Settings/AboutSettings")
external aboutSettingsScreen: Registry.screenComponent = "AboutSettingsScreen"

@module("#/screens/Settings/AppIconSettings")
external appIconSettingsScreen: Registry.screenComponent = "AppIconSettingsScreen"

@module("#/screens/Hashtag") external hashtagScreen: Registry.screenComponent = "default"
@module("#/screens/TopicFeed") external topicFeedScreen: Registry.screenComponent = "default"

@module("#/screens/Messages/Conversation")
external messagesConversationScreen: Registry.screenComponent = "MessagesConversationScreen"

@module("#/screens/Messages/ConversationSettings/ConversationSettingsScreen")
external messagesConversationSettingsScreen: Registry.screenComponent =
  "MessagesConversationSettingsScreen"

@module("#/screens/Messages/JoinRequests")
external messagesJoinRequestsScreen: Registry.screenComponent = "MessagesJoinRequestsScreen"

@module("#/screens/Messages/MessagesSettings")
external messagesSettingsScreen: Registry.screenComponent = "MessagesSettingsScreen"

@module("#/screens/Messages/Inbox")
external messagesInboxScreen: Registry.screenComponent = "MessagesInboxScreen"

@module("#/screens/Notifications/NotificationsActivityList")
external notificationsActivityListScreen: Registry.screenComponent =
  "NotificationsActivityListScreen"

@module("#/screens/Settings/LegacyNotificationSettings")
external legacyNotificationSettingsScreen: Registry.screenComponent =
  "LegacyNotificationSettingsScreen"

@module("#/view/screens/Feeds") external feedsScreen: Registry.screenComponent = "FeedsScreen"

@module("#/screens/StarterPack/StarterPackScreen")
external starterPackScreen: Registry.screenComponent = "StarterPackScreen"

@module("#/screens/StarterPack/StarterPackScreen")
external starterPackScreenShort: Registry.screenComponent = "StarterPackScreenShort"

@module("#/screens/StarterPack/Wizard/StarterPackWizard")
external wizard: Registry.screenComponent = "Wizard"

@module("#/screens/VideoFeed") external videoFeed: Registry.screenComponent = "VideoFeed"

@module("#/screens/Bookmarks")
external bookmarksScreen: Registry.screenComponent = "BookmarksScreen"

@module("#/screens/FindContactsFlowScreen")
external findContactsFlowScreen: Registry.screenComponent = "FindContactsFlowScreen"

@module("#/screens/Messages/components/splitView/MessagesSplitViewLayout")
external messagesSplitLayout: Registry.screenLayout = "renderMessagesSplitViewLayout"

let lazyScreen = (stack, name, component, options) =>
  React.jsx(Registry.screen(stack), {name, getComponent: () => component, options})

let eagerScreen = (stack, name, component, options) =>
  React.jsx(Registry.screen(stack), {name, component, options})

let commonScreens = (stack, unreadCountLabel) => {
  let title = descriptor =>
    Headings.bskyTitle(Lingui.translate(Lingui.global, descriptor), unreadCountLabel)
  let publicScreen = (name, component, descriptor) =>
    lazyScreen(stack, name, component, Registry.Static({title: title(descriptor)}))
  let authScreen = (name, component, descriptor) =>
    lazyScreen(
      stack,
      name,
      component,
      Registry.Static({title: title(descriptor), requireAuth: true}),
    )
  let dynamic = (name, component, options) =>
    lazyScreen(stack, name, component, Registry.Dynamic(options))
  <>
    {publicScreen("NotFound", notFoundScreen, Lingui.msgTag`Not Found`)}
    {authScreen("Atmosphere", atmosphereScreen, Lingui.msgTag`Atmosphere`)}
    {authScreen("AtmosphereActivityList", atmosphereActivityListScreen, Lingui.msgTag`Activity`)}
    {eagerScreen(
      stack,
      "Lists",
      listsScreen,
      Registry.Static({title: title(Lingui.msgTag`Lists`), requireAuth: true}),
    )}
    {authScreen("Moderation", moderationScreen, Lingui.msgTag`Moderation`)}
    {authScreen("ModerationInbox", moderationInboxScreen, Lingui.msgTag`Moderation inbox`)}
    {authScreen(
      "ModerationInboxSettings",
      moderationInboxSettingsScreen,
      Lingui.msgTag`Mod inbox settings`,
    )}
    {authScreen(
      "ModerationInboxReportDetails",
      moderationInboxReportDetailsScreen,
      Lingui.msgTag`Your report`,
    )}
    {authScreen(
      "ModerationInboxNoticeDetails",
      moderationInboxNoticeDetailsScreen,
      Lingui.msgTag`Notice`,
    )}
    {authScreen("ModerationModlists", moderationModlistsScreen, Lingui.msgTag`Moderation Lists`)}
    {authScreen("ModerationMutedAccounts", moderationMutedAccounts, Lingui.msgTag`Muted Accounts`)}
    {authScreen(
      "ModerationBlockedAccounts",
      moderationBlockedAccounts,
      Lingui.msgTag`Blocked Accounts`,
    )}
    {authScreen(
      "ModerationInteractionSettings",
      moderationInteractionSettings,
      Lingui.msgTag`Post Interaction Settings`,
    )}
    {authScreen(
      "ModerationVerificationSettings",
      moderationVerificationSettings,
      Lingui.msgTag`Verification Settings`,
    )}
    {authScreen("Settings", settingsScreen, Lingui.msgTag`Settings`)}
    {authScreen("LanguageSettings", languageSettingsScreen, Lingui.msgTag`Language Settings`)}
    {dynamic("Profile", profileScreen, ({route}) => {
      title: Headings.bskyTitle(`@${Registry.titleParams(route).name}`, unreadCountLabel),
    })}
    {dynamic("ProfileFollowers", profileFollowersScreen, ({route}) => {
      title: title(
        Lingui.msgTag`People following @${Lingui.Text(Registry.titleParams(route).name)}`,
      ),
    })}
    {dynamic("ProfileFollows", profileFollowsScreen, ({route}) => {
      title: title(
        Lingui.msgTag`People followed by @${Lingui.Text(Registry.titleParams(route).name)}`,
      ),
    })}
    {dynamic("ProfileKnownFollowers", profileKnownFollowersScreen, ({route}) => {
      title: title(
        Lingui.msgTag`Followers of @${Lingui.Text(Registry.titleParams(route).name)} that you know`,
      ),
    })}
    {authScreen("ProfileList", profileListScreen, Lingui.msgTag`List`)}
    {dynamic("ProfileSearch", profileSearchScreen, ({route}) => {
      title: title(Lingui.msgTag`Search @${Lingui.Text(Registry.titleParams(route).name)}'s posts`),
    })}
    {dynamic("PostThread", postThreadScreen, ({route}) => {
      title: title(Lingui.msgTag`Post by @${Lingui.Text(Registry.titleParams(route).name)}`),
    })}
    {/* The full-screen share modal covers the iOS tab bar; Android hides it instead. */}
    {lazyScreen(
      stack,
      "PostImage",
      postImageScreen,
      Registry.Static({
        title: title(Lingui.msgTag`Share as image`),
        requireAuth: true,
        presentation: #fullScreenModal,
        animation: #slide_from_bottom,
      }),
    )}
    {dynamic("PostLikedBy", postLikedByScreen, ({route}) => {
      title: title(Lingui.msgTag`Post by @${Lingui.Text(Registry.titleParams(route).name)}`),
    })}
    {dynamic("PostRepostedBy", postRepostedByScreen, ({route}) => {
      title: title(Lingui.msgTag`Post by @${Lingui.Text(Registry.titleParams(route).name)}`),
    })}
    {dynamic("PostQuotes", postQuotesScreen, ({route}) => {
      title: title(Lingui.msgTag`Post by @${Lingui.Text(Registry.titleParams(route).name)}`),
    })}
    {dynamic("PostEditHistory", postEditHistoryScreen, ({route}) => {
      title: title(Lingui.msgTag`Post by @${Lingui.Text(Registry.titleParams(route).name)}`),
    })}
    {publicScreen("CustomFeed", customFeedScreen, Lingui.msgTag`Feed`)}
    {publicScreen("CustomFeedLikedBy", customFeedLikedByScreen, Lingui.msgTag`Liked by`)}
    {publicScreen("ProfileLabelerLikedBy", profileLabelerLikedByScreen, Lingui.msgTag`Liked by`)}
    {authScreen("Debug", storybookScreen, Lingui.msgTag`Storybook`)}
    {authScreen("DebugMod", debugModScreen, Lingui.msgTag`Moderation states`)}
    {authScreen("InviteScanner", inviteScannerScreen, Lingui.msgTag`Scan QR code`)}
    {publicScreen(
      "SharedPreferencesTester",
      sharedPreferencesTesterScreen,
      Lingui.msgTag`Shared Preferences Tester`,
    )}
    {authScreen("Log", logScreen, Lingui.msgTag`Log`)}
    {publicScreen("Support", supportScreen, Lingui.msgTag`Support`)}
    {publicScreen("PrivacyPolicy", privacyPolicyScreen, Lingui.msgTag`Privacy Policy`)}
    {publicScreen("TermsOfService", termsOfServiceScreen, Lingui.msgTag`Terms of Service`)}
    {publicScreen(
      "CommunityGuidelines",
      communityGuidelinesScreen,
      Lingui.msgTag`Community Guidelines`,
    )}
    {publicScreen("CopyrightPolicy", copyrightPolicyScreen, Lingui.msgTag`Copyright Policy`)}
    {authScreen("AppPasswords", appPasswordsScreen, Lingui.msgTag`App Passwords`)}
    {authScreen("SavedFeeds", savedFeeds, Lingui.msgTag`Edit My Feeds`)}
    {authScreen(
      "PreferencesFollowingFeed",
      followingFeedPreferencesScreen,
      Lingui.msgTag`Following Feed Preferences`,
    )}
    {authScreen("PreferencesThreads", threadPreferencesScreen, Lingui.msgTag`Threads Preferences`)}
    {authScreen(
      "PreferencesExternalEmbeds",
      externalMediaPreferencesScreen,
      Lingui.msgTag`External Media Preferences`,
    )}
    {authScreen(
      "AccessibilitySettings",
      accessibilitySettingsScreen,
      Lingui.msgTag`Accessibility Settings`,
    )}
    {authScreen("AppearanceSettings", appearanceSettingsScreen, Lingui.msgTag`Appearance`)}
    {authScreen("AccountSettings", accountSettingsScreen, Lingui.msgTag`Account`)}
    {authScreen("BetaFeaturesSettings", betaFeaturesSettingsScreen, Lingui.msgTag`Beta features`)}
    {authScreen(
      "AutomationLabelSettings",
      automationLabelSettingsScreen,
      Lingui.msgTag`Automation Label`,
    )}
    {authScreen(
      "PrivacyAndSecuritySettings",
      privacyAndSecuritySettingsScreen,
      Lingui.msgTag`Privacy and Security`,
    )}
    {authScreen(
      "ActivityPrivacySettings",
      activityPrivacySettingsScreen,
      Lingui.msgTag`Privacy and Security`,
    )}
    {authScreen("FindContactsSettings", findContactsSettingsScreen, Lingui.msgTag`Find Contacts`)}
    {authScreen(
      "NotificationSettings",
      notificationSettingsScreen,
      Lingui.msgTag`Notification settings`,
    )}
    {authScreen(
      "ActivityNotificationSettings",
      activityNotificationSettingsScreen,
      Lingui.msgTag`Activity notifications`,
    )}
    {authScreen(
      "ContentAndMediaSettings",
      contentAndMediaSettingsScreen,
      Lingui.msgTag`Content and Media`,
    )}
    {authScreen("InterestsSettings", interestsSettingsScreen, Lingui.msgTag`Your interests`)}
    {authScreen("AboutSettings", aboutSettingsScreen, Lingui.msgTag`About`)}
    {authScreen("AppIconSettings", appIconSettingsScreen, Lingui.msgTag`App Icon`)}
    {publicScreen("Hashtag", hashtagScreen, Lingui.msgTag`Hashtag`)}
    {publicScreen("TopicFeed", topicFeedScreen, Lingui.msgTag`Topic`)}
    {React.jsxs(
      Registry.group(stack),
      {
        screenLayout: messagesSplitLayout,
        children: React.array([
          authScreen("MessagesConversation", messagesConversationScreen, Lingui.msgTag`Chat`),
          authScreen(
            "MessagesConversationSettings",
            messagesConversationSettingsScreen,
            Lingui.msgTag`Group chat settings`,
          ),
          authScreen(
            "MessagesJoinRequests",
            messagesJoinRequestsScreen,
            Lingui.msgTag`Requests to join`,
          ),
          authScreen("MessagesSettings", messagesSettingsScreen, Lingui.msgTag`Chat settings`),
          authScreen("MessagesInbox", messagesInboxScreen, Lingui.msgTag`Chat request inbox`),
        ]),
      },
    )}
    {authScreen(
      "NotificationsActivityList",
      notificationsActivityListScreen,
      Lingui.msgTag`Notifications`,
    )}
    {authScreen(
      "LegacyNotificationSettings",
      legacyNotificationSettingsScreen,
      Lingui.msgTag`Notification settings`,
    )}
    {publicScreen("Feeds", feedsScreen, Lingui.msgTag`Feeds`)}
    {publicScreen("StarterPack", starterPackScreen, Lingui.msgTag`Starter Pack`)}
    {publicScreen("StarterPackShort", starterPackScreenShort, Lingui.msgTag`Starter Pack`)}
    {authScreen("StarterPackWizard", wizard, Lingui.msgTag`Create a Starter Pack`)}
    {authScreen("StarterPackEdit", wizard, Lingui.msgTag`Edit your Starter Pack`)}
    {authScreen("VideoFeed", videoFeed, Lingui.msgTag`Video Feed`)}
    {authScreen("Bookmarks", bookmarksScreen, Lingui.msgTag`Saved Posts`)}
    {lazyScreen(
      stack,
      "FindContactsFlow",
      findContactsFlowScreen,
      Registry.Static({
        title: title(Lingui.msgTag`Find Contacts`),
        requireAuth: true,
        gestureEnabled: false,
      }),
    )}
  </>
}
