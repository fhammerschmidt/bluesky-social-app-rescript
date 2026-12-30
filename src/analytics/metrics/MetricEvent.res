type event<'payload> = string

@inline let initialized: event<AppMetricPayloads.initialized> = "init"
@inline let experimentViewed: event<AppMetricPayloads.experimentViewed> = "experiment:viewed"
@inline let featureViewed: event<AppMetricPayloads.featureViewed> = "feature:viewed"
@inline let stateBackground: event<AppMetricPayloads.empty> = "state:background"
@inline let stateForeground: event<AppMetricPayloads.empty> = "state:foreground"
@inline let routerNavigate: event<AppMetricPayloads.routerNavigate> = "router:navigate"

@inline
let deepLinkReferrerReceived: event<
  AppMetricPayloads.deepLinkReferrerReceived,
> = "deepLink:referrerReceived"

@inline let navClick: event<AppMetricPayloads.navClick> = "nav:click"

// View an existing metric callback with a payload-polymorphic field. It is
// deliberately private to prevent callers manufacturing a partial context.
type sink = {metric: 'payload. (event<'payload>, 'payload) => unit}

@inline let accountLoggedIn: event<AccountMetricPayloads.loggedIn> = "account:loggedIn"
@inline let accountLoggedOut: event<AccountMetricPayloads.loggedOut> = "account:loggedOut"
@inline let accountCreateBegin: event<AppMetricPayloads.empty> = "account:create:begin"

@inline
let accountCreateSuccess: event<AccountMetricPayloads.signupMetrics> = "account:create:success"

@inline
let notificationsOpenApp: event<NotificationMetricPayloads.openApp> = "notifications:openApp"

@inline
let notificationsRequest: event<NotificationMetricPayloads.request> = "notifications:request"

@inline
let notificationsBundleExpand: event<
  NotificationMetricPayloads.bundleExpand,
> = "notifications:bundleExpand"

@inline
let notificationsTabDisplayed: event<
  NotificationMetricPayloads.tabDisplayed,
> = "notifications:tabDisplayed"

@inline
let notificationsRefresh: event<NotificationMetricPayloads.refresh> = "notifications:refresh"

@inline
let notificationsRefreshPillImpression: event<
  NotificationMetricPayloads.impression,
> = "notifications:refreshPill:impression"

@inline
let notificationsRefreshPillPress: event<
  NotificationMetricPayloads.press,
> = "notifications:refreshPill:press"

@inline
let notificationsRefreshPillHide: event<
  NotificationMetricPayloads.hide,
> = "notifications:refreshPill:hide"

@inline let signupNextPressed: event<AuthMetricPayloads.nextPressed> = "signup:nextPressed"
@inline let signupBackPressed: event<AuthMetricPayloads.backPressed> = "signup:backPressed"
@inline let signupCaptchaSuccess: event<AppMetricPayloads.empty> = "signup:captchaSuccess"
@inline let signupCaptchaFailure: event<AuthMetricPayloads.captchaFailure> = "signup:captchaFailure"
@inline let signupCaptchaSlow: event<AppMetricPayloads.empty> = "signup:captchaSlow"

@inline
let signupCaptchaBlockedLoad: event<
  AuthMetricPayloads.captchaBlockedLoad,
> = "signup:captchaBlockedLoad"

@inline
let signupCaptchaBackPress: event<AuthMetricPayloads.captchaBackPress> = "signup:captchaBackPress"

@inline let signupAttestTimeout: event<AppMetricPayloads.empty> = "signup:attestTimeout"

@inline
let signupCreateAccountFailure: event<
  AuthMetricPayloads.createAccountFailure,
> = "signup:createAccountFailure"

@inline let signupFieldError: event<AuthMetricPayloads.fieldError> = "signup:fieldError"
@inline let signupBackgrounded: event<AuthMetricPayloads.backgrounded> = "signup:backgrounded"
@inline let signupHandleTaken: event<AuthMetricPayloads.handleAvailability> = "signup:handleTaken"

@inline
let signupHandleAvailable: event<AuthMetricPayloads.handleAvailability> = "signup:handleAvailable"

@inline
let signupHandleSuggestionSelected: event<
  AuthMetricPayloads.handleSuggestionSelected,
> = "signup:handleSuggestionSelected"

@inline
let signinHostingProviderPressed: event<
  AuthMetricPayloads.hostingProviderPressed,
> = "signin:hostingProviderPressed"

@inline
let signinHostingProviderFailedResolution: event<
  AppMetricPayloads.empty,
> = "signin:hostingProviderFailedResolution"

@inline let signinSuccess: event<AuthMetricPayloads.signinSuccess> = "signin:success"
@inline let signinBackPressed: event<AuthMetricPayloads.signinBackPressed> = "signin:backPressed"

@inline
let signinForgotPasswordPressed: event<AppMetricPayloads.empty> = "signin:forgotPasswordPressed"

@inline let signinPasswordReset: event<AppMetricPayloads.empty> = "signin:passwordReset"

@inline
let signinPasswordResetSuccess: event<AppMetricPayloads.empty> = "signin:passwordResetSuccess"

@inline
let signinPasswordResetFailure: event<AppMetricPayloads.empty> = "signin:passwordResetFailure"

@inline let splashSignInPressed: event<AppMetricPayloads.empty> = "splash:signInPressed"

@inline
let splashCreateAccountPressed: event<AppMetricPayloads.empty> = "splash:createAccountPressed"

@inline let welcomeModalSignupClicked: event<AppMetricPayloads.empty> = "welcomeModal:signupClicked"

@inline
let welcomeModalExploreClicked: event<AppMetricPayloads.empty> = "welcomeModal:exploreClicked"

@inline let welcomeModalSigninClicked: event<AppMetricPayloads.empty> = "welcomeModal:signinClicked"
@inline let welcomeModalDismissed: event<AppMetricPayloads.empty> = "welcomeModal:dismissed"
@inline let welcomeModalPresented: event<AppMetricPayloads.empty> = "welcomeModal:presented"

@inline
let onboardingInterestsNextPressed: event<
  OnboardingMetricPayloads.interestsNextPressed,
> = "onboarding:interests:nextPressed"

@inline
let onboardingInterestsDisabledNextPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:interests:disabledNextPressed"

@inline
let onboardingSuggestedAccountsTabPressed: event<
  OnboardingMetricPayloads.suggestedAccountsTabPressed,
> = "onboarding:suggestedAccounts:tabPressed"

@inline
let onboardingSuggestedAccountsFollowAllPressed: event<
  OnboardingMetricPayloads.suggestedAccountsFollowAllPressed,
> = "onboarding:suggestedAccounts:followAllPressed"

@inline
let onboardingSuggestedAccountsNextPressed: event<
  OnboardingMetricPayloads.suggestedAccountsNextPressed,
> = "onboarding:suggestedAccounts:nextPressed"

@inline
let onboardingFollowingFeedNextPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:followingFeed:nextPressed"

@inline
let onboardingAlgoFeedsNextPressed: event<
  OnboardingMetricPayloads.algoFeedsNextPressed,
> = "onboarding:algoFeeds:nextPressed"

@inline
let onboardingTopicalFeedsNextPressed: event<
  OnboardingMetricPayloads.topicalFeedsNextPressed,
> = "onboarding:topicalFeeds:nextPressed"

@inline
let onboardingModerationNextPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:moderation:nextPressed"

@inline
let onboardingProfileNextPressed: event<AppMetricPayloads.empty> = "onboarding:profile:nextPressed"

@inline
let onboardingFinishedNextPressed: event<
  OnboardingMetricPayloads.finishedNextPressed,
> = "onboarding:finished:nextPressed"

@inline
let onboardingFinishedAvatarResult: event<
  OnboardingMetricPayloads.finishedAvatarResult,
> = "onboarding:finished:avatarResult"

@inline
let onboardingValuePropStepOneNextPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:valueProp:stepOne:nextPressed"

@inline
let onboardingValuePropStepTwoNextPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:valueProp:stepTwo:nextPressed"

@inline
let onboardingValuePropSkipPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:valueProp:skipPressed"

@inline
let ageAssuranceNavigateToSettings: event<
  AppMetricPayloads.empty,
> = "ageAssurance:navigateToSettings"

@inline
let ageAssuranceDismissFeedBanner: event<AppMetricPayloads.empty> = "ageAssurance:dismissFeedBanner"

@inline
let ageAssuranceDismissSettingsNotice: event<
  AppMetricPayloads.empty,
> = "ageAssurance:dismissSettingsNotice"

@inline
let ageAssuranceInitDialogOpen: event<
  AgeAssuranceMetricPayloads.initDialogOpen,
> = "ageAssurance:initDialogOpen"

@inline
let ageAssuranceInitDialogSubmit: event<AppMetricPayloads.empty> = "ageAssurance:initDialogSubmit"

@inline
let ageAssuranceApiBegin: event<AgeAssuranceMetricPayloads.apiBegin> = "ageAssurance:api:begin"

@inline
let ageAssuranceInitDialogError: event<
  AgeAssuranceMetricPayloads.initDialogError,
> = "ageAssurance:initDialogError"

@inline
let ageAssuranceRedirectDialogOpen: event<
  AppMetricPayloads.empty,
> = "ageAssurance:redirectDialogOpen"

@inline
let ageAssuranceRedirectDialogSuccess: event<
  AppMetricPayloads.empty,
> = "ageAssurance:redirectDialogSuccess"

@inline
let ageAssuranceRedirectDialogFail: event<
  AppMetricPayloads.empty,
> = "ageAssurance:redirectDialogFail"

@inline
let ageAssuranceAppealDialogOpen: event<AppMetricPayloads.empty> = "ageAssurance:appealDialogOpen"

@inline
let ageAssuranceAppealDialogSubmit: event<
  AppMetricPayloads.empty,
> = "ageAssurance:appealDialogSubmit"

@inline
let ageAssuranceNoAccessScreenShown: event<
  AgeAssuranceMetricPayloads.noAccessScreenShown,
> = "ageAssurance:noAccessScreen:shown"

@inline
let ageAssuranceNoAccessScreenOpenBirthdateDialog: event<
  AppMetricPayloads.empty,
> = "ageAssurance:noAccessScreen:openBirthdateDialog"

@inline
let ageAssuranceNoAccessScreenOpenDeleteAccountDialog: event<
  AppMetricPayloads.empty,
> = "ageAssurance:noAccessScreen:openDeleteAccountDialog"

@inline
let onboardingContactsPresented: event<AppMetricPayloads.empty> = "onboarding:contacts:presented"

@inline let onboardingContactsBegin: event<AppMetricPayloads.empty> = "onboarding:contacts:begin"

@inline
let onboardingContactsSkipPressed: event<
  AppMetricPayloads.empty,
> = "onboarding:contacts:skipPressed"

@inline
let onboardingContactsContactsShared: event<
  AppMetricPayloads.empty,
> = "onboarding:contacts:contactsShared"

@inline
let onboardingContactsNextPressed: event<
  OnboardingMetricPayloads.contactsNextPressed,
> = "onboarding:contacts:nextPressed"

@inline let chatCreate: event<ChatMetricPayloads.chatCreate> = "chat:create"
@inline let chatOpen: event<ChatMetricPayloads.chatOpen> = "chat:open"

@inline
let chatMessageReplySend: event<ChatMetricPayloads.chatMessageReplySend> = "chat:message:reply:send"

@inline let chatMessageReplyTap: event<ChatMetricPayloads.conversation> = "chat:message:reply:tap"
@inline let groupchatCreate: event<ChatMetricPayloads.groupchatCreate> = "groupchat:create"

@inline
let groupchatLandingPageView: event<
  ChatMetricPayloads.groupchatLandingPageView,
> = "groupchat:landingPage:view"

@inline
let groupchatInviteLinkRedeem: event<AppMetricPayloads.empty> = "groupchat:inviteLink:redeem"

@inline
let groupchatMessageSend: event<ChatMetricPayloads.ownedConversation> = "groupchat:message:send"

@inline let groupchatMute: event<ChatMetricPayloads.conversation> = "groupchat:mute"
@inline let groupchatUnmute: event<ChatMetricPayloads.conversation> = "groupchat:unmute"
@inline let groupchatLeave: event<ChatMetricPayloads.ownedConversation> = "groupchat:leave"

@inline
let groupchatSettingsView: event<ChatMetricPayloads.ownedConversation> = "groupchat:settings:view"

@inline
let groupchatInviteLinkShareButtonPress: event<
  ChatMetricPayloads.groupchatInviteLinkShareButtonPress,
> = "groupchat:inviteLink:shareButton:press"

@inline
let groupchatInviteLinkShared: event<
  ChatMetricPayloads.groupchatInviteLinkShared,
> = "groupchat:inviteLink:shared"

@inline
let groupchatOwnerEditName: event<ChatMetricPayloads.conversation> = "groupchat:owner:editName"

@inline let groupchatOwnerLock: event<ChatMetricPayloads.conversation> = "groupchat:owner:lock"
@inline let groupchatOwnerUnlock: event<ChatMetricPayloads.conversation> = "groupchat:owner:unlock"

@inline
let groupchatOwnerKickMember: event<ChatMetricPayloads.conversation> = "groupchat:owner:kickMember"

@inline
let groupchatOwnerInviteMember: event<
  ChatMetricPayloads.conversation,
> = "groupchat:owner:inviteMember"

@inline
let groupchatOwnerJoinRequestAccept: event<
  ChatMetricPayloads.conversation,
> = "groupchat:owner:joinRequest:accept"

@inline
let groupchatOwnerJoinRequestReject: event<
  ChatMetricPayloads.conversation,
> = "groupchat:owner:joinRequest:reject"

@inline
let groupchatOwnerInviteLinkCreate: event<
  ChatMetricPayloads.conversation,
> = "groupchat:owner:inviteLink:create"

@inline
let groupchatOwnerInviteLinkDisable: event<
  ChatMetricPayloads.conversation,
> = "groupchat:owner:inviteLink:disable"

@inline
let groupchatJoinMemberLimitReached: event<
  ChatMetricPayloads.conversation,
> = "groupchat:join:memberLimitReached"

@inline let contactsNuxCtaPressed: event<AppMetricPayloads.empty> = "contacts:nux:ctaPressed"
@inline let contactsNuxBannerPressed: event<AppMetricPayloads.empty> = "contacts:nux:bannerPressed"

@inline
let contactsNuxBannerDismissed: event<AppMetricPayloads.empty> = "contacts:nux:bannerDismissed"

@inline
let contactsPhonePhoneEntered: event<
  ContactMetricPayloads.entryPointMetric,
> = "contacts:phone:phoneEntered"

@inline
let contactsPhonePhoneVerified: event<
  ContactMetricPayloads.entryPointMetric,
> = "contacts:phone:phoneVerified"

@inline
let contactsPermissionRequest: event<
  ContactMetricPayloads.permissionRequest,
> = "contacts:permission:request"

@inline
let contactsImportSuccess: event<ContactMetricPayloads.importSuccess> = "contacts:import:success"

@inline
let contactsImportFailure: event<ContactMetricPayloads.importFailure> = "contacts:import:failure"

@inline
let contactsMatchesFollow: event<ContactMetricPayloads.entryPointMetric> = "contacts:matches:follow"

@inline
let contactsMatchesFollowAll: event<
  ContactMetricPayloads.matchesFollowAll,
> = "contacts:matches:followAll"

@inline
let contactsMatchesDismiss: event<
  ContactMetricPayloads.entryPointMetric,
> = "contacts:matches:dismiss"

@inline
let contactsMatchesInvite: event<ContactMetricPayloads.entryPointMetric> = "contacts:matches:invite"

@inline
let contactsSettingsPresented: event<
  ContactMetricPayloads.settingsPresented,
> = "contacts:settings:presented"

@inline let contactsSettingsFollow: event<AppMetricPayloads.empty> = "contacts:settings:follow"

@inline
let contactsSettingsFollowAll: event<
  ContactMetricPayloads.settingsFollowAll,
> = "contacts:settings:followAll"

@inline let contactsSettingsDismiss: event<AppMetricPayloads.empty> = "contacts:settings:dismiss"

@inline
let contactsSettingsResync: event<ContactMetricPayloads.settingsResync> = "contacts:settings:resync"

@inline
let contactsSettingsRemoveData: event<AppMetricPayloads.empty> = "contacts:settings:removeData"

@inline let inviteNuxPresented: event<AppMetricPayloads.empty> = "invite:nux:presented"
@inline let inviteNuxTryItPressed: event<AppMetricPayloads.empty> = "invite:nux:tryItPressed"
@inline let inviteDialogOpen: event<InviteMetricPayloads.dialogOpen> = "invite:dialog:open"
@inline let inviteActionCopy: event<AppMetricPayloads.empty> = "invite:action:copy"
@inline let inviteActionShare: event<AppMetricPayloads.empty> = "invite:action:share"
@inline let inviteActionDownload: event<AppMetricPayloads.empty> = "invite:action:download"
@inline let inviteActionScan: event<AppMetricPayloads.empty> = "invite:action:scan"
@inline let inviteThemeChange: event<InviteMetricPayloads.themeChange> = "invite:theme:change"

@inline
let inviteScannerScanned: event<InviteMetricPayloads.scannerScanned> = "invite:scanner:scanned"

@inline let inviteFollowersPromoSeen: event<AppMetricPayloads.empty> = "invite:followersPromo:seen"

@inline
let inviteFollowersPromoPress: event<AppMetricPayloads.empty> = "invite:followersPromo:press"

@inline
let inviteFollowersPromoDismiss: event<AppMetricPayloads.empty> = "invite:followersPromo:dismiss"

@inline let profileFollow: event<ProfileMetricPayloads.follow> = "profile:follow"

@inline
let profileFollowersView: event<ProfileMetricPayloads.followersView> = "profile:followers:view"

@inline
let profileFollowersPaginate: event<
  ProfileMetricPayloads.followersPaginate,
> = "profile:followers:paginate"

@inline
let profileFollowingView: event<ProfileMetricPayloads.followersView> = "profile:following:view"

@inline
let profileFollowingPaginate: event<
  ProfileMetricPayloads.followersPaginate,
> = "profile:following:paginate"

@inline let profileMute: event<AppMetricPayloads.empty> = "profile:mute"
@inline let profileUnmute: event<AppMetricPayloads.empty> = "profile:unmute"
@inline let profileMuteReposts: event<AppMetricPayloads.empty> = "profile:muteReposts"
@inline let profileUnmuteReposts: event<AppMetricPayloads.empty> = "profile:unmuteReposts"
@inline let profileBlock: event<AppMetricPayloads.empty> = "profile:block"
@inline let profileUnblock: event<AppMetricPayloads.empty> = "profile:unblock"
@inline let suggestedUserFollow: event<SuggestedUserMetricPayloads.follow> = "suggestedUser:follow"
@inline let suggestedUserPress: event<SuggestedUserMetricPayloads.press> = "suggestedUser:press"
@inline let suggestedUserSeen: event<SuggestedUserMetricPayloads.seen> = "suggestedUser:seen"

@inline
let suggestedUserSeeMore: event<SuggestedUserMetricPayloads.seeMore> = "suggestedUser:seeMore"

@inline
let suggestedUserDismiss: event<SuggestedUserMetricPayloads.dismiss> = "suggestedUser:dismiss"

@inline let profileUnfollow: event<ProfileMetricPayloads.unfollow> = "profile:unfollow"
@inline let starterPackAddUser: event<StarterPackMetricPayloads.addUser> = "starterPack:addUser"

@inline
let starterPackRemoveUser: event<StarterPackMetricPayloads.removeUser> = "starterPack:removeUser"

@inline let starterPackShare: event<StarterPackMetricPayloads.share> = "starterPack:share"

@inline
let starterPackFollowAll: event<StarterPackMetricPayloads.followAll> = "starterPack:followAll"

@inline
let starterPackSuggestionSeen: event<
  StarterPackMetricPayloads.suggestionSeen,
> = "starterPack:suggestion:seen"

@inline
let starterPackSuggestionPress: event<
  StarterPackMetricPayloads.suggestionPress,
> = "starterPack:suggestion:press"

@inline let starterPackDelete: event<AppMetricPayloads.empty> = "starterPack:delete"
@inline let starterPackOptOut: event<StarterPackMetricPayloads.optOut> = "starterPack:optOut"
@inline let starterPackCreate: event<StarterPackMetricPayloads.create> = "starterPack:create"

@inline
let starterPackConvertToList: event<
  StarterPackMetricPayloads.convertToList,
> = "starterPack:convertToList"

@inline
let starterPackCtaPress: event<StarterPackMetricPayloads.starterPack> = "starterPack:ctaPress"

@inline let starterPackOpened: event<StarterPackMetricPayloads.starterPack> = "starterPack:opened"

@inline
let profileHeaderSuggestedFollowsCardPress: event<
  AppMetricPayloads.empty,
> = "profile:header:suggestedFollowsCard:press"

@inline let profileAddToStarterPack: event<AppMetricPayloads.empty> = "profile:addToStarterPack"
@inline let reportDialogOpen: event<ReportMetricPayloads.dialogOpen> = "reportDialog:open"
@inline let reportDialogClose: event<AppMetricPayloads.empty> = "reportDialog:close"
@inline let reportDialogSuccess: event<ReportMetricPayloads.success> = "reportDialog:success"
@inline let reportDialogFailure: event<AppMetricPayloads.empty> = "reportDialog:failure"
@inline let verificationCreate: event<AppMetricPayloads.empty> = "verification:create"
@inline let verificationRevoke: event<AppMetricPayloads.empty> = "verification:revoke"
@inline let verificationBadgeClick: event<AppMetricPayloads.empty> = "verification:badge:click"

@inline
let verificationLearnMore: event<VerificationMetricPayloads.learnMore> = "verification:learn-more"

@inline
let verificationSettingsHideBadges: event<
  AppMetricPayloads.empty,
> = "verification:settings:hideBadges"

@inline
let verificationSettingsUnHideBadges: event<
  AppMetricPayloads.empty,
> = "verification:settings:unHideBadges"

@inline
let profileAssociatedGermClickToChat: event<
  AppMetricPayloads.empty,
> = "profile:associated:germ:click-to-chat"

@inline
let profileAssociatedGermClickSelfInfo: event<
  AppMetricPayloads.empty,
> = "profile:associated:germ:click-self-info"

@inline
let profileAssociatedGermSelfDisconnect: event<
  AppMetricPayloads.empty,
> = "profile:associated:germ:self-disconnect"

@inline
let profileAssociatedGermSelfReconnect: event<
  AppMetricPayloads.empty,
> = "profile:associated:germ:self-reconnect"

@inline let profileLinksClick: event<ProfileMetricPayloads.linksClick> = "profile:links:click"

@inline
let profileLinksImpression: event<
  ProfileMetricPayloads.linksImpression,
> = "profile:links:impression"

@inline let profileEditOpen: event<AppMetricPayloads.empty> = "profile:edit:open"
@inline let profilePronounsSave: event<ProfileMetricPayloads.pronounsSave> = "profile:pronouns:save"

@inline
let profileLinksEditorOpen: event<
  ProfileMetricPayloads.linksEditorOpen,
> = "profile:links:editorOpen"

@inline let profileLinksAdd: event<ProfileMetricPayloads.linksAdd> = "profile:links:add"
@inline let profileLinksRemove: event<ProfileMetricPayloads.linksAdd> = "profile:links:remove"
@inline let profileLinksPreview: event<ProfileMetricPayloads.linksClick> = "profile:links:preview"

@inline
let profileLinksRejected: event<ProfileMetricPayloads.linksRejected> = "profile:links:rejected"

@inline let postShowMore: event<PostMetricPayloads.postWithPosition> = "post:showMore"
@inline let postShowLess: event<PostMetricPayloads.postWithPosition> = "post:showLess"
@inline let composerGifOpen: event<AppMetricPayloads.empty> = "composer:gif:open"
@inline let composerGifSelect: event<AppMetricPayloads.empty> = "composer:gif:select"
@inline let composerImageEdit: event<ComposerMetricPayloads.imageEdit> = "composer:image:edit"

@inline
let composerThreadgateOpen: event<
  ComposerMetricPayloads.threadgateOpen,
> = "composer:threadgate:open"

@inline
let composerThreadgateSave: event<
  ComposerMetricPayloads.threadgateSave,
> = "composer:threadgate:save"

@inline let composerOpen: event<ComposerMetricPayloads.opened> = "composer:open"
@inline let draftSave: event<DraftMetricPayloads.save> = "draft:save"
@inline let draftLoad: event<DraftMetricPayloads.load> = "draft:load"
@inline let draftDelete: event<DraftMetricPayloads.delete> = "draft:delete"
@inline let draftListOpen: event<DraftMetricPayloads.listOpen> = "draft:listOpen"
@inline let draftPost: event<DraftMetricPayloads.post> = "draft:post"
@inline let draftDiscard: event<DraftMetricPayloads.discard> = "draft:discard"
@inline let postCreate: event<PostMetricPayloads.created> = "post:create"
@inline let threadCreate: event<ThreadMetricPayloads.created> = "thread:create"
@inline let postEditOpen: event<PostMetricPayloads.editOpen> = "post:edit:open"
@inline let postEditSave: event<PostMetricPayloads.editSession> = "post:edit:save"
@inline let postEditError: event<PostMetricPayloads.editError> = "post:edit:error"
@inline let postEditCancel: event<PostMetricPayloads.editSession> = "post:edit:cancel"
@inline let postEditTimeUp: event<PostMetricPayloads.editSession> = "post:edit:timeUp"
@inline let postEditHistoryView: event<PostMetricPayloads.editHistoryView> = "post:editHistory:view"
@inline let postLike: event<PostMetricPayloads.like> = "post:like"
@inline let postRepost: event<PostMetricPayloads.postReference> = "post:repost"
@inline let postUnlike: event<PostMetricPayloads.postReference> = "post:unlike"
@inline let postUnrepost: event<PostMetricPayloads.postReference> = "post:unrepost"
@inline let postMute: event<PostMetricPayloads.postWithPosition> = "post:mute"
@inline let postUnmute: event<PostMetricPayloads.postWithPosition> = "post:unmute"
@inline let postPin: event<AppMetricPayloads.empty> = "post:pin"
@inline let postUnpin: event<AppMetricPayloads.empty> = "post:unpin"
@inline let postBookmark: event<PostMetricPayloads.bookmark> = "post:bookmark"
@inline let postUnbookmark: event<PostMetricPayloads.bookmark> = "post:unbookmark"
@inline let postClickReply: event<PostMetricPayloads.postWithPosition> = "post:clickReply"
@inline let postClickQuotePost: event<PostMetricPayloads.postWithPosition> = "post:clickQuotePost"

@inline
let postClickthroughAuthor: event<PostMetricPayloads.postWithPosition> = "post:clickthroughAuthor"

@inline
let postClickthroughItem: event<PostMetricPayloads.postWithPosition> = "post:clickthroughItem"

@inline
let postClickthroughEmbed: event<PostMetricPayloads.postWithPosition> = "post:clickthroughEmbed"

@inline let postQuotesView: event<PostMetricPayloads.quotesView> = "post:quotes:view"
@inline let postView: event<PostMetricPayloads.view> = "post:view"

@inline
let composerLanguageSuggestLanguage: event<
  ComposerMetricPayloads.languageSuggestion,
> = "composer:language:suggestLanguage"

@inline
let composerLanguageAcceptSuggestion: event<
  ComposerMetricPayloads.languageSuggestion,
> = "composer:language:acceptSuggestion"

@inline
let composerLanguageDeclineSuggestion: event<
  ComposerMetricPayloads.languageSuggestion,
> = "composer:language:declineSuggestion"

@inline
let composerLanguageReplyNudgeAccept: event<
  ComposerMetricPayloads.replyNudge,
> = "composer:language:replyNudgeAccept"

@inline
let composerLanguageReplyNudgeDecline: event<
  ComposerMetricPayloads.replyNudge,
> = "composer:language:replyNudgeDecline"

@inline
let composerLanguageNudgeUser: event<
  ComposerMetricPayloads.languageSuggestion,
> = "composer:language:nudgeUser"

@inline
let composerLanguageLangSelectorPressed: event<
  ComposerMetricPayloads.languageLangSelectorPressed,
> = "composer:language:langSelectorPressed"

@inline
let postMenuOpenMuteWordsDialog: event<
  PostMetricPayloads.postReference,
> = "postMenu:openMuteWordsDialog"

@inline let postMenuMuteAccount: event<PostMetricPayloads.postReference> = "postMenu:muteAccount"

@inline
let postMenuUnmuteAccount: event<PostMetricPayloads.postReference> = "postMenu:unmuteAccount"

@inline let postMenuBlockAccount: event<PostMetricPayloads.postReference> = "postMenu:blockAccount"
@inline let postMenuReportPost: event<PostMetricPayloads.postReference> = "postMenu:reportPost"
@inline let postShare: event<PostMetricPayloads.share> = "post:share"

@inline
let threadClickShowOtherReplies: event<AppMetricPayloads.empty> = "thread:click:showOtherReplies"

@inline
let threadClickHideReplyForMe: event<AppMetricPayloads.empty> = "thread:click:hideReplyForMe"

@inline
let threadClickHideReplyForEveryone: event<
  AppMetricPayloads.empty,
> = "thread:click:hideReplyForEveryone"

@inline let threadPreferencesLoad: event<dict<unknown>> = "thread:preferences:load"
@inline let threadPreferencesUpdate: event<dict<unknown>> = "thread:preferences:update"

@inline
let threadClickHeaderMenuOpen: event<AppMetricPayloads.empty> = "thread:click:headerMenuOpen"

@inline
let threadClickEditOwnThreadgate: event<AppMetricPayloads.empty> = "thread:click:editOwnThreadgate"

@inline
let threadClickViewSomeoneElsesThreadgate: event<
  AppMetricPayloads.empty,
> = "thread:click:viewSomeoneElsesThreadgate"

@inline
let postPhotoEmbedImpression: event<
  PostMetricPayloads.photoEmbedImpression,
> = "post:photoEmbed:impression"

@inline let postPhotoEmbedOpen: event<PostMetricPayloads.photoEmbedOpen> = "post:photoEmbed:open"

@inline
let postPhotoEmbedCarouselSwipe: event<
  PostMetricPayloads.photoEmbedCarouselSwipe,
> = "post:photoEmbed:carouselSwipe"

@inline
let postPhotoEmbedLightboxSwipe: event<
  PostMetricPayloads.photoEmbedLightboxSwipe,
> = "post:photoEmbed:lightboxSwipe"

@inline let postLikedByClick: event<AppMetricPayloads.empty> = "post:likedBy:click"

@inline let webListSize: event<WebListMetricPayloads.webListSize> = "web:list:size"
@inline let webListLongTasks: event<WebListMetricPayloads.webListLongTasks> = "web:list:longTasks"
@inline let homeFeedDisplayed: event<FeedMetricPayloads.homeFeedDisplayed> = "home:feedDisplayed"
@inline let feedEndReached: event<FeedMetricPayloads.feedEndReached> = "feed:endReached"
@inline let feedRefresh: event<FeedMetricPayloads.feedRefresh> = "feed:refresh"
@inline let feedSave: event<FeedMetricPayloads.plainChange> = "feed:save"
@inline let feedSaveFromExplore: event<FeedMetricPayloads.exploreChange> = "feed:save"
@inline let feedUnsave: event<FeedMetricPayloads.plainChange> = "feed:unsave"
@inline let feedUnsaveFromExplore: event<FeedMetricPayloads.exploreChange> = "feed:unsave"
@inline let feedPin: event<FeedMetricPayloads.plainChange> = "feed:pin"
@inline let feedPinFromExplore: event<FeedMetricPayloads.exploreChange> = "feed:pin"
@inline let feedUnpin: event<FeedMetricPayloads.plainChange> = "feed:unpin"
@inline let feedUnpinFromExplore: event<FeedMetricPayloads.exploreChange> = "feed:unpin"
@inline let feedLike: event<FeedMetricPayloads.plainChange> = "feed:like"
@inline let feedUnlike: event<FeedMetricPayloads.plainChange> = "feed:unlike"
@inline let feedShare: event<FeedMetricPayloads.plainChange> = "feed:share"

@inline
let feedSuggestionSeen: event<FeedMetricPayloads.feedSuggestionSeen> = "feed:suggestion:seen"

@inline
let feedSuggestionPress: event<FeedMetricPayloads.feedSuggestionSeen> = "feed:suggestion:press"

@inline let feedClickthrough: event<FeedMetricPayloads.feedClickthrough> = "feed:clickthrough"
@inline let feedEngaged: event<FeedMetricPayloads.feedClickthrough> = "feed:engaged"
@inline let feedSeen: event<FeedMetricPayloads.feedClickthrough> = "feed:seen"

@inline
let feedDiscoverEmptyError: event<
  FeedMetricPayloads.feedDiscoverEmptyError,
> = "feed:discover:emptyError"

@inline let composerPromptPress: event<AppMetricPayloads.empty> = "composerPrompt:press"

@inline
let composerPromptCameraPress: event<AppMetricPayloads.empty> = "composerPrompt:camera:press"

@inline
let composerPromptGalleryPress: event<AppMetricPayloads.empty> = "composerPrompt:gallery:press"

@inline let bookmarksView: event<AppMetricPayloads.empty> = "bookmarks:view"
@inline let bookmarksPostClicked: event<AppMetricPayloads.empty> = "bookmarks:post-clicked"
@inline let profileCardSeen: event<FeedMetricPayloads.profileCardSeen> = "profileCard:seen"
@inline let linkClicked: event<FeedMetricPayloads.linkClicked> = "link:clicked"

@inline
let feedInterstitialFeedCardPress: event<
  AppMetricPayloads.empty,
> = "feed:interstitial:feedCard:press"

@inline
let desktopFeedsFeedClick: event<
  FeedMetricPayloads.desktopFeedsFeedClick,
> = "desktopFeeds:feed:click"

@inline let postViewCountsShow: event<FeedMetricPayloads.postViewCountsShow> = "postViewCounts:show"
@inline let postViewCountsHide: event<FeedMetricPayloads.postViewCountsShow> = "postViewCounts:hide"

@inline
let trendingTopicsShow: event<DiscoveryMetricPayloads.trendingTopicsShow> = "trendingTopics:show"

@inline
let trendingTopicsHide: event<DiscoveryMetricPayloads.trendingTopicsHide> = "trendingTopics:hide"

@inline
let trendingTopicSeen: event<DiscoveryMetricPayloads.trendingTopicSeen> = "trendingTopic:seen"

@inline
let trendingTopicClick: event<DiscoveryMetricPayloads.trendingTopicClick> = "trendingTopic:click"

@inline let trendingWidgetInstalled: event<AppMetricPayloads.empty> = "trendingWidget:installed"
@inline let trendingWidgetUninstalled: event<AppMetricPayloads.empty> = "trendingWidget:uninstalled"

@inline
let trendingWidgetExploreClick: event<
  DiscoveryMetricPayloads.trendingWidgetExploreClick,
> = "trendingWidget:explore:click"

@inline
let trendingVideosShow: event<DiscoveryMetricPayloads.trendingTopicsShow> = "trendingVideos:show"

@inline
let trendingVideosHide: event<DiscoveryMetricPayloads.trendingVideosHide> = "trendingVideos:hide"

@inline let videoCardClick: event<DiscoveryMetricPayloads.videoCardClick> = "videoCard:click"

@inline
let exploreModuleSeen: event<DiscoveryMetricPayloads.exploreModuleSeen> = "explore:module:seen"

@inline
let exploreModuleSearchButtonPress: event<
  DiscoveryMetricPayloads.exploreModuleSearchButtonPress,
> = "explore:module:searchButtonPress"

@inline
let exploreSuggestedAccountsTabPressed: event<
  DiscoveryMetricPayloads.exploreSuggestedAccountsTabPressed,
> = "explore:suggestedAccounts:tabPressed"

@inline let searchQuery: event<SearchMetricPayloads.searchQuery> = "search:query"

@inline
let searchResultsLoaded: event<SearchMetricPayloads.searchResultsLoaded> = "search:results:loaded"

@inline let searchResultPress: event<SearchMetricPayloads.searchResultPress> = "search:result:press"
@inline let searchRecentPress: event<SearchMetricPayloads.searchRecentPress> = "search:recent:press"

@inline
let searchRecentClearAll: event<
  SearchMetricPayloads.searchRecentClearAll,
> = "search:recent:clearAll"

@inline
let searchAutocompletePress: event<
  SearchMetricPayloads.searchRecentPress,
> = "search:autocomplete:press"

@inline
let searchAdvancedPress: event<SearchMetricPayloads.searchAdvancedPress> = "search:advanced:press"

@inline
let searchShareLinkPress: event<SearchMetricPayloads.searchAdvancedPress> = "search:shareLink:press"

@inline
let searchAddFilterPress: event<SearchMetricPayloads.searchAdvancedPress> = "search:addFilter:press"

@inline let progressGuideHide: event<AppMetricPayloads.empty> = "progressGuide:hide"

@inline
let progressGuideFollowDialogOpen: event<
  AppMetricPayloads.empty,
> = "progressGuide:followDialog:open"

@inline let liveCreate: event<LiveMetricPayloads.liveCreate> = "live:create"
@inline let liveEdit: event<LiveMetricPayloads.liveCreate> = "live:edit"
@inline let liveRemove: event<AppMetricPayloads.empty> = "live:remove"
@inline let liveCardOpen: event<LiveMetricPayloads.liveCardOpen> = "live:card:open"
@inline let liveCardWatch: event<LiveMetricPayloads.liveCardWatch> = "live:card:watch"
@inline let liveCardOpenProfile: event<LiveMetricPayloads.liveCardWatch> = "live:card:openProfile"
@inline let liveViewProfile: event<LiveMetricPayloads.liveCardWatch> = "live:view:profile"
@inline let liveViewPost: event<LiveMetricPayloads.liveViewPost> = "live:view:post"

@inline
let liveEventsFeedBannerSeen: event<
  LiveMetricPayloads.liveEventsFeedBannerSeen,
> = "liveEvents:feedBanner:seen"

@inline
let liveEventsFeedBannerClick: event<
  LiveMetricPayloads.liveEventsFeedBannerSeen,
> = "liveEvents:feedBanner:click"

@inline
let liveEventsFeedBannerHide: event<
  LiveMetricPayloads.liveEventsFeedBannerSeen,
> = "liveEvents:feedBanner:hide"

@inline
let liveEventsFeedBannerUnhide: event<
  LiveMetricPayloads.liveEventsFeedBannerSeen,
> = "liveEvents:feedBanner:unhide"

@inline
let liveEventsHideAllFeedBanners: event<
  LiveMetricPayloads.liveEventsHideAllFeedBanners,
> = "liveEvents:hideAllFeedBanners"

@inline
let liveEventsUnhideAllFeedBanners: event<
  LiveMetricPayloads.liveEventsHideAllFeedBanners,
> = "liveEvents:unhideAllFeedBanners"

@inline let tmdShare: event<AppMetricPayloads.empty> = "tmd:share"
@inline let tmdDownload: event<AppMetricPayloads.empty> = "tmd:download"
@inline let tmdPost: event<AppMetricPayloads.empty> = "tmd:post"
@inline let translate: event<TranslationMetricPayloads.translate> = "translate"
@inline let translateResult: event<TranslationMetricPayloads.translateResult> = "translate:result"

@inline
let translateOverride: event<TranslationMetricPayloads.translateOverride> = "translate:override"

@inline
let sharePressCopyLink: event<ShareMetricPayloads.sharePressCopyLink> = "share:press:copyLink"

@inline
let sharePressNativeShare: event<
  ShareMetricPayloads.sharePressNativeShare,
> = "share:press:nativeShare"

@inline
let shareNativeShareResult: event<
  ShareMetricPayloads.shareNativeShareResult,
> = "share:nativeShare:result"

@inline
let sharePressOpenDmSearch: event<
  ShareMetricPayloads.sharePressOpenDmSearch,
> = "share:press:openDmSearch"

@inline
let sharePressDmSelected: event<
  ShareMetricPayloads.sharePressOpenDmSearch,
> = "share:press:dmSelected"

@inline
let sharePressRecentDm: event<ShareMetricPayloads.sharePressRecentDm> = "share:press:recentDm"

@inline let shareDmSend: event<ShareMetricPayloads.shareDmSend> = "share:dm:send"
@inline let sharePressEmbed: event<ShareMetricPayloads.sharePressEmbed> = "share:press:embed"

@inline
let sharePressPlatform: event<ShareMetricPayloads.sharePressPlatform> = "share:press:platform"

@inline
let sharePlatformOpenFailed: event<
  ShareMetricPayloads.sharePlatformOpenFailed,
> = "share:platform:openFailed"

@inline
let sharePressPostImage: event<ShareMetricPayloads.sharePressPostImage> = "share:press:postImage"

@inline
let sharePostImageShare: event<ShareMetricPayloads.sharePostImageShare> = "share:postImage:share"

@inline
let sharePostImageSave: event<ShareMetricPayloads.sharePostImageShare> = "share:postImage:save"

@inline
let sharePostImageFailed: event<ShareMetricPayloads.sharePostImageFailed> = "share:postImage:failed"

@inline
let embedStandardSiteView: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:view"

@inline
let embedStandardSiteArticlePress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:article:press"

@inline
let embedStandardSiteArticleLongPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:article:longPress"

@inline
let embedStandardSitePublicationPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:publication:press"

@inline
let embedStandardSitePublicationLongPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:publication:longPress"

@inline
let embedStandardSitePublicationCtaPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:publicationCta:press"

@inline
let embedStandardSitePublicationCtaLongPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:publicationCta:longPress"

@inline
let embedStandardSiteSubscribePress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:subscribe:press"

@inline
let embedStandardSiteSubscribeLongPress: event<
  EmbedMetricPayloads.embedStandardSiteView,
> = "embed:standardSite:subscribe:longPress"

@inline
let embedStandardSiteAuthorHandlePress: event<
  EmbedMetricPayloads.embedStandardSiteAuthorHandlePress,
> = "embed:standardSite:authorHandle:press"

@inline
let videoPlaybackFailed: event<VideoMetricPayloads.videoPlaybackFailed> = "video:playback:failed"

@inline let videoImpression: event<VideoMetricPayloads.videoImpression> = "video:impression"

@inline
let videoPlaybackStart: event<VideoMetricPayloads.videoPlaybackStart> = "video:playback:start"

@inline
let videoPlaybackDuration: event<
  VideoMetricPayloads.videoPlaybackDuration,
> = "video:playback:duration"

@inline
let externalEmbedPlayerActivated: event<
  VideoMetricPayloads.externalEmbedPlayerActivated,
> = "externalEmbed:playerActivated"

@inline let videoUploadPicked: event<VideoMetricPayloads.videoUploadPicked> = "video:upload:picked"

@inline
let videoUploadCompressStarted: event<
  VideoMetricPayloads.videoUploadCompressStarted,
> = "video:upload:compressStarted"

@inline let videoUploadProbed: event<VideoMetricPayloads.videoUploadProbed> = "video:upload:probed"

@inline
let videoUploadCompressCompleted: event<
  VideoMetricPayloads.videoUploadCompressCompleted,
> = "video:upload:compressCompleted"

@inline
let videoUploadCompressSkipped: event<
  VideoMetricPayloads.videoUploadCompressSkipped,
> = "video:upload:compressSkipped"

@inline
let videoUploadCompressFailed: event<
  VideoMetricPayloads.videoUploadCompressFailed,
> = "video:upload:compressFailed"

@inline
let videoUploadUploadStarted: event<
  VideoMetricPayloads.videoUploadUploadStarted,
> = "video:upload:uploadStarted"

@inline
let videoUploadUploadCompleted: event<
  VideoMetricPayloads.videoUploadUploadCompleted,
> = "video:upload:uploadCompleted"

@inline
let videoUploadUploadFailed: event<
  VideoMetricPayloads.videoUploadUploadFailed,
> = "video:upload:uploadFailed"

@inline
let videoUploadProcessingStarted: event<
  VideoMetricPayloads.videoUploadProcessingStarted,
> = "video:upload:processingStarted"

@inline
let videoUploadProcessingCompleted: event<
  VideoMetricPayloads.videoUploadProcessingCompleted,
> = "video:upload:processingCompleted"

@inline
let videoUploadProcessingFailed: event<
  VideoMetricPayloads.videoUploadProcessingFailed,
> = "video:upload:processingFailed"

@inline
let videoUploadPublished: event<VideoMetricPayloads.videoUploadPublished> = "video:upload:published"

@inline
let videoUploadAbandoned: event<VideoMetricPayloads.videoUploadAbandoned> = "video:upload:abandoned"

@inline let testAllAlways: event<AppMetricPayloads.empty> = "test:all:always"
@inline let testAllSometimes: event<AppMetricPayloads.empty> = "test:all:sometimes"

@inline
let testAllBoostedByGate1: event<
  MiscMetricPayloads.testAllBoostedByGate1,
> = "test:all:boosted_by_gate1"

@inline
let testAllBoostedByGate2: event<
  MiscMetricPayloads.testAllBoostedByGate2,
> = "test:all:boosted_by_gate2"

@inline
let testAllBoostedByBoth: event<
  MiscMetricPayloads.testAllBoostedByBoth,
> = "test:all:boosted_by_both"

@inline let testGate1Always: event<AppMetricPayloads.empty> = "test:gate1:always"
@inline let testGate1Sometimes: event<AppMetricPayloads.empty> = "test:gate1:sometimes"
@inline let testGate2Always: event<AppMetricPayloads.empty> = "test:gate2:always"
@inline let testGate2Sometimes: event<AppMetricPayloads.empty> = "test:gate2:sometimes"

@inline
let moderationSubscribedToLabeler: event<AppMetricPayloads.empty> = "moderation:subscribedToLabeler"

@inline
let moderationUnsubscribedFromLabeler: event<
  AppMetricPayloads.empty,
> = "moderation:unsubscribedFromLabeler"

@inline
let moderationChangeLabelPreference: event<
  ModerationMetricPayloads.moderationChangeLabelPreference,
> = "moderation:changeLabelPreference"

@inline
let moderationSubscribedToList: event<
  ModerationMetricPayloads.moderationSubscribedToList,
> = "moderation:subscribedToList"

@inline
let moderationUnsubscribedFromList: event<
  ModerationMetricPayloads.moderationSubscribedToList,
> = "moderation:unsubscribedFromList"

@inline
let moderationInboxView: event<
  ModerationMetricPayloads.moderationInboxView,
> = "moderation:inbox:view"

@inline
let moderationInboxFilter: event<
  ModerationMetricPayloads.moderationInboxFilter,
> = "moderation:inbox:filter"

@inline
let moderationInboxMarkAllAsRead: event<
  ModerationMetricPayloads.moderationInboxView,
> = "moderation:inbox:markAllAsRead"

@inline
let moderationInboxViewAccountStatus: event<
  ModerationMetricPayloads.moderationInboxViewAccountStatus,
> = "moderation:inbox:viewAccountStatus"

@inline
let moderationInboxViewReport: event<AppMetricPayloads.empty> = "moderation:inbox:viewReport"

@inline
let moderationInboxViewNotice: event<AppMetricPayloads.empty> = "moderation:inbox:viewNotice"

@inline
let moderationInboxStartAppeal: event<
  ModerationMetricPayloads.moderationInboxStartAppeal,
> = "moderation:inbox:startAppeal"

@inline
let moderationInboxSubmitAppeal: event<
  ModerationMetricPayloads.moderationInboxStartAppeal,
> = "moderation:inbox:submitAppeal"

@inline let botLabelToggle: event<ModerationMetricPayloads.botLabelToggle> = "bot:label:toggle"
@inline let botBadgeClick: event<AppMetricPayloads.empty> = "bot:badge:click"

@inline
let contentVisibilityAlgorithmicRecommendationsChange: event<
  ModerationMetricPayloads.contentVisibilityAlgorithmicRecommendationsChange,
> = "contentVisibility:algorithmicRecommendations:change"

@inline
let activitySubscriptionEnable: event<
  PreferenceMetricPayloads.activitySubscriptionEnable,
> = "activitySubscription:enable"

@inline
let activitySubscriptionDisable: event<AppMetricPayloads.empty> = "activitySubscription:disable"

@inline
let activityPreferenceChangeChannels: event<
  PreferenceMetricPayloads.activityPreferenceChangeChannels,
> = "activityPreference:changeChannels"

@inline
let activityPreferenceChangeFilter: event<
  PreferenceMetricPayloads.activityPreferenceChangeFilter,
> = "activityPreference:changeFilter"

@inline let blockedGeoOverlayShown: event<AppMetricPayloads.empty> = "blockedGeoOverlay:shown"
@inline let atmosphereInfoPress: event<AppMetricPayloads.empty> = "atmosphere:info:press"

@inline
let atmosphereFeedbackOpen: event<AtmosphereMetricTypes.feedbackOpen> = "atmosphere:feedback:open"

@inline
let atmosphereTabDisplayed: event<AtmosphereMetricTypes.tabDisplayed> = "atmosphere:tab:displayed"

@inline
let atmosphereTabDuration: event<AtmosphereMetricTypes.tabDuration> = "atmosphere:tab:duration"

@inline let atmosphereContentLoaded: event<AtmosphereMetricTypes.load> = "atmosphere:content:loaded"

@inline
let atmosphereContentRefresh: event<AtmosphereMetricTypes.context> = "atmosphere:content:refresh"

@inline
let atmosphereContentImpression: event<
  AtmosphereMetricTypes.contentContext,
> = "atmosphere:content:impression"

@inline
let atmosphereContentPress: event<AtmosphereMetricTypes.contentContext> = "atmosphere:content:press"

@inline
let atmosphereContentAction: event<
  AtmosphereMetricTypes.contentAction,
> = "atmosphere:content:action"

@inline
let atmosphereListPageLoaded: event<AtmosphereMetricTypes.pageLoaded> = "atmosphere:list:pageLoaded"

@inline let atmosphereMenuOpened: event<AtmosphereMetricTypes.menuOpened> = "atmosphere:menu:opened"

@inline
let atmosphereMenuAction: event<AtmosphereMetricTypes.menuActionPayload> = "atmosphere:menu:action"

@inline
let atmosphereProfilePress: event<AtmosphereMetricTypes.profilePress> = "atmosphere:profile:press"

@inline
let atmosphereActivityGroupViewAll: event<
  AtmosphereMetricTypes.groupViewAll,
> = "atmosphere:activity:group:viewAll"

@inline
let atmosphereInterstitialSeen: event<
  AtmosphereMetricTypes.interstitialSeen,
> = "atmosphere:interstitial:seen"

@inline
let atmosphereInterstitialLiveNowSeen: event<
  AtmosphereMetricTypes.liveNowSeenContext,
> = "atmosphere:interstitial:liveNow:seen"

@inline
let atmosphereInterstitialFeaturedAppsSeeMore: event<
  AtmosphereMetricTypes.context,
> = "atmosphere:interstitial:featuredApps:seeMore"

@inline
let atmosphereAppCardDetailsOpened: event<
  AtmosphereMetricTypes.appContext,
> = "atmosphere:appCard:detailsOpened"

@inline
let atmosphereAppDialogWebsitePressed: event<
  AtmosphereMetricTypes.appContext,
> = "atmosphere:appDialog:websitePressed"

@inline
let atmosphereAppDialogProfilePressed: event<
  AtmosphereMetricTypes.appContext,
> = "atmosphere:appDialog:profilePressed"

@inline
let atmosphereAppsTabCategorySelected: event<
  AtmosphereMetricTypes.categorySelected,
> = "atmosphere:appsTab:categorySelected"

@inline let geoDebug: event<AppMetricPayloads.empty> = "geo:debug"
@inline let appQrCardSeen: event<PreferenceMetricPayloads.appQrCardSeen> = "appQrCard:seen"
@inline let appQrCardDismiss: event<PreferenceMetricPayloads.appQrCardSeen> = "appQrCard:dismiss"
@inline let appQrCardOpen: event<PreferenceMetricPayloads.appQrCardSeen> = "appQrCard:open"

@inline
let appQrCardStoreRedirect: event<
  PreferenceMetricPayloads.appQrCardStoreRedirect,
> = "appQrCard:storeRedirect"

@inline let appQrCardInstall: event<PreferenceMetricPayloads.appQrCardSeen> = "appQrCard:install"

@inline
let betaFeaturesToggle: event<PreferenceMetricPayloads.betaFeaturesToggle> = "betaFeatures:toggle"

@inline
let betaFeaturesFeedbackOpen: event<
  PreferenceMetricPayloads.betaFeaturesFeedbackOpen,
> = "betaFeatures:feedback:open"

@inline
let betaFeaturesFeedbackSubmit: event<
  PreferenceMetricPayloads.betaFeaturesFeedbackSubmit,
> = "betaFeatures:feedback:submit"
