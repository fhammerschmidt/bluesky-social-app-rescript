let \"Nux" = dict{
  "NeueTypography": "NeueTypography",
  "ExploreInterestsCard": "ExploreInterestsCard",
  "InitialVerificationAnnouncement": "InitialVerificationAnnouncement",
  "ActivitySubscriptions": "ActivitySubscriptions",
  "AtmosphereNux": "AtmosphereNux",
  "AtmosphereFirstActionWelcomeDialog": "AtmosphereFirstActionWelcomeDialog",
  "AtmosphereActivityFeedHint": "AtmosphereActivityFeedHint",
  "AgeAssuranceDismissibleNotice": "AgeAssuranceDismissibleNotice",
  "AgeAssuranceDismissibleFeedBanner": "AgeAssuranceDismissibleFeedBanner",
  "BookmarksAnnouncement": "BookmarksAnnouncement",
  "FindContactsAnnouncement": "FindContactsAnnouncement",
  "FindContactsDismissibleBanner": "FindContactsDismissibleBanner",
  "LiveNowBetaDialog": "LiveNowBetaDialog",
  "DraftsAnnouncement": "DraftsAnnouncement",
  "GroupChatsAnnouncement": "GroupChatsAnnouncement",
  "InviteFriendsAnnouncement": "InviteFriendsAnnouncement",
  "IPadBetaAnnouncement": "IPadBetaAnnouncement",
  "EditPostsAnnouncement": "EditPostsAnnouncement",
  "PostViewCountHint": "PostViewCountHint",
  "PolicyUpdate202508": "PolicyUpdate202508",
}

let nuxNames = Set.fromArray(JsObject.values(\"Nux"))

let \"NuxSchemas": dict<Nullable.t<ZodSchema.t>> = dict{
  "NeueTypography": Nullable.undefined,
  "ExploreInterestsCard": Nullable.undefined,
  "InitialVerificationAnnouncement": Nullable.undefined,
  "ActivitySubscriptions": Nullable.undefined,
  "AtmosphereNux": Nullable.undefined,
  "AtmosphereFirstActionWelcomeDialog": Nullable.undefined,
  "AtmosphereActivityFeedHint": Nullable.undefined,
  "AgeAssuranceDismissibleNotice": Nullable.undefined,
  "AgeAssuranceDismissibleFeedBanner": Nullable.undefined,
  "PolicyUpdate202508": Nullable.undefined,
  "BookmarksAnnouncement": Nullable.undefined,
  "FindContactsAnnouncement": Nullable.undefined,
  "FindContactsDismissibleBanner": Nullable.undefined,
  "LiveNowBetaDialog": Nullable.undefined,
  "DraftsAnnouncement": Nullable.undefined,
  "GroupChatsAnnouncement": Nullable.undefined,
  "InviteFriendsAnnouncement": Nullable.undefined,
  "IPadBetaAnnouncement": Nullable.undefined,
  "EditPostsAnnouncement": Nullable.undefined,
  "PostViewCountHint": Nullable.undefined,
}

@get_index external schema: (dict<Nullable.t<ZodSchema.t>>, string) => Nullable.t<ZodSchema.t> = ""
