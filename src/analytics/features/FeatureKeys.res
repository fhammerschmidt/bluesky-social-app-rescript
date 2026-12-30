// Known application feature gates; GrowthBook may also deliver unknown flags.
type key = [
  | #is_bsky_team
  | #debug_feed_context
  | #"import_contacts:onboarding:disable"
  | #"import_contacts:settings:disable"
  | #"live_now_beta:disable"
  | #"group_chats:disable"
  | #"composer:language_detection:enable"
  | #"post_gallery_embed:enable"
  | #"post_feed:known_likers:enable"
  | #"post_thread:known_likers:enable"
  | #"follow_sort:enable"
  | #"following_v2:enable"
  | #"onboarding:interests:required:enable"
  | #"atmosphere_screen:enable"
  | #"post_view_counts:enable"
  | #"post_image:enable"
  | #"web_list:virtualization:enable"
  | #"web_app_qr_card:enable"
  | #"polls:enable"
  | #"native_menus:enable"
  | #"topics:enable"
  | #"atmosphere_screen:blog_post:config"
  | #"starter_packs:config"
  | #"trending_discover:values"
  | #"trending_explore_topics_count:value"
  | #"aa-test"
]

// The existing TypeScript enum is a public runtime dictionary of named keys.
let all = dict{
  "IsBskyTeam": "is_bsky_team",
  "DebugFeedContext": "debug_feed_context",
  "ImportContactsOnboardingDisable": "import_contacts:onboarding:disable",
  "ImportContactsSettingsDisable": "import_contacts:settings:disable",
  "LiveNowBetaDisable": "live_now_beta:disable",
  "GroupChatsDisable": "group_chats:disable",
  "ComposerLanguageDetectionEnable": "composer:language_detection:enable",
  "PostGalleryEmbedEnable": "post_gallery_embed:enable",
  "PostFeedKnownLikersEnable": "post_feed:known_likers:enable",
  "PostThreadKnownLikersEnable": "post_thread:known_likers:enable",
  "FollowSortEnable": "follow_sort:enable",
  "FollowingV2Enable": "following_v2:enable",
  "OnboardingInterestsRequiredEnable": "onboarding:interests:required:enable",
  "AtmosphereScreenEnable": "atmosphere_screen:enable",
  "PostViewCountsEnable": "post_view_counts:enable",
  "PostImageEnable": "post_image:enable",
  "WebListVirtualizationEnable": "web_list:virtualization:enable",
  "WebAppQrCardEnable": "web_app_qr_card:enable",
  "PollsEnable": "polls:enable",
  "NativeMenusEnable": "native_menus:enable",
  "TopicsEnable": "topics:enable",
  "AtmosphereScreenBlogPostConfig": "atmosphere_screen:blog_post:config",
  "StarterPacksConfig": "starter_packs:config",
  "TrendingDiscoverValues": "trending_discover:values",
  "TrendingExploreTopicsCountValue": "trending_explore_topics_count:value",
  "AATest": "aa-test",
}

let \"Features" = all
