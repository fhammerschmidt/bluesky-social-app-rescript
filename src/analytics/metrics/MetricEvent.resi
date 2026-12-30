// A typed event key is represented by its original string. The private
// constructor binds the key to its payload without allocating a wrapper.
type event<'payload> = private string

@inline("init") let initialized: event<AppMetricPayloads.initialized>
@inline("experiment:viewed") let experimentViewed: event<AppMetricPayloads.experimentViewed>
@inline("feature:viewed") let featureViewed: event<AppMetricPayloads.featureViewed>
@inline("state:background") let stateBackground: event<AppMetricPayloads.empty>
@inline("state:foreground") let stateForeground: event<AppMetricPayloads.empty>
@inline("router:navigate") let routerNavigate: event<AppMetricPayloads.routerNavigate>

@inline("deepLink:referrerReceived")
let deepLinkReferrerReceived: event<AppMetricPayloads.deepLinkReferrerReceived>

@inline("nav:click") let navClick: event<AppMetricPayloads.navClick>

type sink = private {metric: 'payload. (event<'payload>, 'payload) => unit}

@inline("account:loggedIn") let accountLoggedIn: event<AccountMetricPayloads.loggedIn>
@inline("account:loggedOut") let accountLoggedOut: event<AccountMetricPayloads.loggedOut>
@inline("account:create:begin") let accountCreateBegin: event<AppMetricPayloads.empty>

@inline("account:create:success")
let accountCreateSuccess: event<AccountMetricPayloads.signupMetrics>

@inline("notifications:openApp") let notificationsOpenApp: event<NotificationMetricPayloads.openApp>
@inline("notifications:request") let notificationsRequest: event<NotificationMetricPayloads.request>

@inline("notifications:bundleExpand")
let notificationsBundleExpand: event<NotificationMetricPayloads.bundleExpand>

@inline("notifications:tabDisplayed")
let notificationsTabDisplayed: event<NotificationMetricPayloads.tabDisplayed>

@inline("notifications:refresh") let notificationsRefresh: event<NotificationMetricPayloads.refresh>

@inline("notifications:refreshPill:impression")
let notificationsRefreshPillImpression: event<NotificationMetricPayloads.impression>

@inline("notifications:refreshPill:press")
let notificationsRefreshPillPress: event<NotificationMetricPayloads.press>

@inline("notifications:refreshPill:hide")
let notificationsRefreshPillHide: event<NotificationMetricPayloads.hide>

@inline("signup:nextPressed") let signupNextPressed: event<AuthMetricPayloads.nextPressed>
@inline("signup:backPressed") let signupBackPressed: event<AuthMetricPayloads.backPressed>
@inline("signup:captchaSuccess") let signupCaptchaSuccess: event<AppMetricPayloads.empty>
@inline("signup:captchaFailure") let signupCaptchaFailure: event<AuthMetricPayloads.captchaFailure>
@inline("signup:captchaSlow") let signupCaptchaSlow: event<AppMetricPayloads.empty>

@inline("signup:captchaBlockedLoad")
let signupCaptchaBlockedLoad: event<AuthMetricPayloads.captchaBlockedLoad>

@inline("signup:captchaBackPress")
let signupCaptchaBackPress: event<AuthMetricPayloads.captchaBackPress>

@inline("signup:attestTimeout") let signupAttestTimeout: event<AppMetricPayloads.empty>

@inline("signup:createAccountFailure")
let signupCreateAccountFailure: event<AuthMetricPayloads.createAccountFailure>

@inline("signup:fieldError") let signupFieldError: event<AuthMetricPayloads.fieldError>
@inline("signup:backgrounded") let signupBackgrounded: event<AuthMetricPayloads.backgrounded>
@inline("signup:handleTaken") let signupHandleTaken: event<AuthMetricPayloads.handleAvailability>

@inline("signup:handleAvailable")
let signupHandleAvailable: event<AuthMetricPayloads.handleAvailability>

@inline("signup:handleSuggestionSelected")
let signupHandleSuggestionSelected: event<AuthMetricPayloads.handleSuggestionSelected>

@inline("signin:hostingProviderPressed")
let signinHostingProviderPressed: event<AuthMetricPayloads.hostingProviderPressed>

@inline("signin:hostingProviderFailedResolution")
let signinHostingProviderFailedResolution: event<AppMetricPayloads.empty>

@inline("signin:success") let signinSuccess: event<AuthMetricPayloads.signinSuccess>
@inline("signin:backPressed") let signinBackPressed: event<AuthMetricPayloads.signinBackPressed>

@inline("signin:forgotPasswordPressed")
let signinForgotPasswordPressed: event<AppMetricPayloads.empty>

@inline("signin:passwordReset") let signinPasswordReset: event<AppMetricPayloads.empty>

@inline("signin:passwordResetSuccess")
let signinPasswordResetSuccess: event<AppMetricPayloads.empty>

@inline("signin:passwordResetFailure")
let signinPasswordResetFailure: event<AppMetricPayloads.empty>

@inline("splash:signInPressed") let splashSignInPressed: event<AppMetricPayloads.empty>

@inline("splash:createAccountPressed")
let splashCreateAccountPressed: event<AppMetricPayloads.empty>

@inline("welcomeModal:signupClicked") let welcomeModalSignupClicked: event<AppMetricPayloads.empty>

@inline("welcomeModal:exploreClicked")
let welcomeModalExploreClicked: event<AppMetricPayloads.empty>

@inline("welcomeModal:signinClicked") let welcomeModalSigninClicked: event<AppMetricPayloads.empty>
@inline("welcomeModal:dismissed") let welcomeModalDismissed: event<AppMetricPayloads.empty>
@inline("welcomeModal:presented") let welcomeModalPresented: event<AppMetricPayloads.empty>

@inline("onboarding:interests:nextPressed")
let onboardingInterestsNextPressed: event<OnboardingMetricPayloads.interestsNextPressed>

@inline("onboarding:interests:disabledNextPressed")
let onboardingInterestsDisabledNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:suggestedAccounts:tabPressed")
let onboardingSuggestedAccountsTabPressed: event<
  OnboardingMetricPayloads.suggestedAccountsTabPressed,
>

@inline("onboarding:suggestedAccounts:followAllPressed")
let onboardingSuggestedAccountsFollowAllPressed: event<
  OnboardingMetricPayloads.suggestedAccountsFollowAllPressed,
>

@inline("onboarding:suggestedAccounts:nextPressed")
let onboardingSuggestedAccountsNextPressed: event<
  OnboardingMetricPayloads.suggestedAccountsNextPressed,
>

@inline("onboarding:followingFeed:nextPressed")
let onboardingFollowingFeedNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:algoFeeds:nextPressed")
let onboardingAlgoFeedsNextPressed: event<OnboardingMetricPayloads.algoFeedsNextPressed>

@inline("onboarding:topicalFeeds:nextPressed")
let onboardingTopicalFeedsNextPressed: event<OnboardingMetricPayloads.topicalFeedsNextPressed>

@inline("onboarding:moderation:nextPressed")
let onboardingModerationNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:profile:nextPressed")
let onboardingProfileNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:finished:nextPressed")
let onboardingFinishedNextPressed: event<OnboardingMetricPayloads.finishedNextPressed>

@inline("onboarding:finished:avatarResult")
let onboardingFinishedAvatarResult: event<OnboardingMetricPayloads.finishedAvatarResult>

@inline("onboarding:valueProp:stepOne:nextPressed")
let onboardingValuePropStepOneNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:valueProp:stepTwo:nextPressed")
let onboardingValuePropStepTwoNextPressed: event<AppMetricPayloads.empty>

@inline("onboarding:valueProp:skipPressed")
let onboardingValuePropSkipPressed: event<AppMetricPayloads.empty>

@inline("ageAssurance:navigateToSettings")
let ageAssuranceNavigateToSettings: event<AppMetricPayloads.empty>

@inline("ageAssurance:dismissFeedBanner")
let ageAssuranceDismissFeedBanner: event<AppMetricPayloads.empty>

@inline("ageAssurance:dismissSettingsNotice")
let ageAssuranceDismissSettingsNotice: event<AppMetricPayloads.empty>

@inline("ageAssurance:initDialogOpen")
let ageAssuranceInitDialogOpen: event<AgeAssuranceMetricPayloads.initDialogOpen>

@inline("ageAssurance:initDialogSubmit")
let ageAssuranceInitDialogSubmit: event<AppMetricPayloads.empty>

@inline("ageAssurance:api:begin")
let ageAssuranceApiBegin: event<AgeAssuranceMetricPayloads.apiBegin>

@inline("ageAssurance:initDialogError")
let ageAssuranceInitDialogError: event<AgeAssuranceMetricPayloads.initDialogError>

@inline("ageAssurance:redirectDialogOpen")
let ageAssuranceRedirectDialogOpen: event<AppMetricPayloads.empty>

@inline("ageAssurance:redirectDialogSuccess")
let ageAssuranceRedirectDialogSuccess: event<AppMetricPayloads.empty>

@inline("ageAssurance:redirectDialogFail")
let ageAssuranceRedirectDialogFail: event<AppMetricPayloads.empty>

@inline("ageAssurance:appealDialogOpen")
let ageAssuranceAppealDialogOpen: event<AppMetricPayloads.empty>

@inline("ageAssurance:appealDialogSubmit")
let ageAssuranceAppealDialogSubmit: event<AppMetricPayloads.empty>

@inline("ageAssurance:noAccessScreen:shown")
let ageAssuranceNoAccessScreenShown: event<AgeAssuranceMetricPayloads.noAccessScreenShown>

@inline("ageAssurance:noAccessScreen:openBirthdateDialog")
let ageAssuranceNoAccessScreenOpenBirthdateDialog: event<AppMetricPayloads.empty>

@inline("ageAssurance:noAccessScreen:openDeleteAccountDialog")
let ageAssuranceNoAccessScreenOpenDeleteAccountDialog: event<AppMetricPayloads.empty>

@inline("onboarding:contacts:presented")
let onboardingContactsPresented: event<AppMetricPayloads.empty>

@inline("onboarding:contacts:begin") let onboardingContactsBegin: event<AppMetricPayloads.empty>

@inline("onboarding:contacts:skipPressed")
let onboardingContactsSkipPressed: event<AppMetricPayloads.empty>

@inline("onboarding:contacts:contactsShared")
let onboardingContactsContactsShared: event<AppMetricPayloads.empty>

@inline("onboarding:contacts:nextPressed")
let onboardingContactsNextPressed: event<OnboardingMetricPayloads.contactsNextPressed>

@inline("chat:create") let chatCreate: event<ChatMetricPayloads.chatCreate>
@inline("chat:open") let chatOpen: event<ChatMetricPayloads.chatOpen>

@inline("chat:message:reply:send")
let chatMessageReplySend: event<ChatMetricPayloads.chatMessageReplySend>

@inline("chat:message:reply:tap") let chatMessageReplyTap: event<ChatMetricPayloads.conversation>
@inline("groupchat:create") let groupchatCreate: event<ChatMetricPayloads.groupchatCreate>

@inline("groupchat:landingPage:view")
let groupchatLandingPageView: event<ChatMetricPayloads.groupchatLandingPageView>

@inline("groupchat:inviteLink:redeem") let groupchatInviteLinkRedeem: event<AppMetricPayloads.empty>

@inline("groupchat:message:send")
let groupchatMessageSend: event<ChatMetricPayloads.ownedConversation>

@inline("groupchat:mute") let groupchatMute: event<ChatMetricPayloads.conversation>
@inline("groupchat:unmute") let groupchatUnmute: event<ChatMetricPayloads.conversation>
@inline("groupchat:leave") let groupchatLeave: event<ChatMetricPayloads.ownedConversation>

@inline("groupchat:settings:view")
let groupchatSettingsView: event<ChatMetricPayloads.ownedConversation>

@inline("groupchat:inviteLink:shareButton:press")
let groupchatInviteLinkShareButtonPress: event<
  ChatMetricPayloads.groupchatInviteLinkShareButtonPress,
>

@inline("groupchat:inviteLink:shared")
let groupchatInviteLinkShared: event<ChatMetricPayloads.groupchatInviteLinkShared>

@inline("groupchat:owner:editName")
let groupchatOwnerEditName: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:lock") let groupchatOwnerLock: event<ChatMetricPayloads.conversation>
@inline("groupchat:owner:unlock") let groupchatOwnerUnlock: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:kickMember")
let groupchatOwnerKickMember: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:inviteMember")
let groupchatOwnerInviteMember: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:joinRequest:accept")
let groupchatOwnerJoinRequestAccept: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:joinRequest:reject")
let groupchatOwnerJoinRequestReject: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:inviteLink:create")
let groupchatOwnerInviteLinkCreate: event<ChatMetricPayloads.conversation>

@inline("groupchat:owner:inviteLink:disable")
let groupchatOwnerInviteLinkDisable: event<ChatMetricPayloads.conversation>

@inline("groupchat:join:memberLimitReached")
let groupchatJoinMemberLimitReached: event<ChatMetricPayloads.conversation>

@inline("contacts:nux:ctaPressed") let contactsNuxCtaPressed: event<AppMetricPayloads.empty>
@inline("contacts:nux:bannerPressed") let contactsNuxBannerPressed: event<AppMetricPayloads.empty>

@inline("contacts:nux:bannerDismissed")
let contactsNuxBannerDismissed: event<AppMetricPayloads.empty>

@inline("contacts:phone:phoneEntered")
let contactsPhonePhoneEntered: event<ContactMetricPayloads.entryPointMetric>

@inline("contacts:phone:phoneVerified")
let contactsPhonePhoneVerified: event<ContactMetricPayloads.entryPointMetric>

@inline("contacts:permission:request")
let contactsPermissionRequest: event<ContactMetricPayloads.permissionRequest>

@inline("contacts:import:success")
let contactsImportSuccess: event<ContactMetricPayloads.importSuccess>

@inline("contacts:import:failure")
let contactsImportFailure: event<ContactMetricPayloads.importFailure>

@inline("contacts:matches:follow")
let contactsMatchesFollow: event<ContactMetricPayloads.entryPointMetric>

@inline("contacts:matches:followAll")
let contactsMatchesFollowAll: event<ContactMetricPayloads.matchesFollowAll>

@inline("contacts:matches:dismiss")
let contactsMatchesDismiss: event<ContactMetricPayloads.entryPointMetric>

@inline("contacts:matches:invite")
let contactsMatchesInvite: event<ContactMetricPayloads.entryPointMetric>

@inline("contacts:settings:presented")
let contactsSettingsPresented: event<ContactMetricPayloads.settingsPresented>

@inline("contacts:settings:follow") let contactsSettingsFollow: event<AppMetricPayloads.empty>

@inline("contacts:settings:followAll")
let contactsSettingsFollowAll: event<ContactMetricPayloads.settingsFollowAll>

@inline("contacts:settings:dismiss") let contactsSettingsDismiss: event<AppMetricPayloads.empty>

@inline("contacts:settings:resync")
let contactsSettingsResync: event<ContactMetricPayloads.settingsResync>

@inline("contacts:settings:removeData")
let contactsSettingsRemoveData: event<AppMetricPayloads.empty>

@inline("invite:nux:presented") let inviteNuxPresented: event<AppMetricPayloads.empty>
@inline("invite:nux:tryItPressed") let inviteNuxTryItPressed: event<AppMetricPayloads.empty>
@inline("invite:dialog:open") let inviteDialogOpen: event<InviteMetricPayloads.dialogOpen>
@inline("invite:action:copy") let inviteActionCopy: event<AppMetricPayloads.empty>
@inline("invite:action:share") let inviteActionShare: event<AppMetricPayloads.empty>
@inline("invite:action:download") let inviteActionDownload: event<AppMetricPayloads.empty>
@inline("invite:action:scan") let inviteActionScan: event<AppMetricPayloads.empty>
@inline("invite:theme:change") let inviteThemeChange: event<InviteMetricPayloads.themeChange>

@inline("invite:scanner:scanned")
let inviteScannerScanned: event<InviteMetricPayloads.scannerScanned>

@inline("invite:followersPromo:seen") let inviteFollowersPromoSeen: event<AppMetricPayloads.empty>
@inline("invite:followersPromo:press") let inviteFollowersPromoPress: event<AppMetricPayloads.empty>

@inline("invite:followersPromo:dismiss")
let inviteFollowersPromoDismiss: event<AppMetricPayloads.empty>

@inline("profile:follow") let profileFollow: event<ProfileMetricPayloads.follow>

@inline("profile:followers:view")
let profileFollowersView: event<ProfileMetricPayloads.followersView>

@inline("profile:followers:paginate")
let profileFollowersPaginate: event<ProfileMetricPayloads.followersPaginate>

@inline("profile:following:view")
let profileFollowingView: event<ProfileMetricPayloads.followersView>

@inline("profile:following:paginate")
let profileFollowingPaginate: event<ProfileMetricPayloads.followersPaginate>

@inline("profile:mute") let profileMute: event<AppMetricPayloads.empty>
@inline("profile:unmute") let profileUnmute: event<AppMetricPayloads.empty>
@inline("profile:muteReposts") let profileMuteReposts: event<AppMetricPayloads.empty>
@inline("profile:unmuteReposts") let profileUnmuteReposts: event<AppMetricPayloads.empty>
@inline("profile:block") let profileBlock: event<AppMetricPayloads.empty>
@inline("profile:unblock") let profileUnblock: event<AppMetricPayloads.empty>
@inline("suggestedUser:follow") let suggestedUserFollow: event<SuggestedUserMetricPayloads.follow>
@inline("suggestedUser:press") let suggestedUserPress: event<SuggestedUserMetricPayloads.press>
@inline("suggestedUser:seen") let suggestedUserSeen: event<SuggestedUserMetricPayloads.seen>

@inline("suggestedUser:seeMore")
let suggestedUserSeeMore: event<SuggestedUserMetricPayloads.seeMore>

@inline("suggestedUser:dismiss")
let suggestedUserDismiss: event<SuggestedUserMetricPayloads.dismiss>

@inline("profile:unfollow") let profileUnfollow: event<ProfileMetricPayloads.unfollow>
@inline("starterPack:addUser") let starterPackAddUser: event<StarterPackMetricPayloads.addUser>

@inline("starterPack:removeUser")
let starterPackRemoveUser: event<StarterPackMetricPayloads.removeUser>

@inline("starterPack:share") let starterPackShare: event<StarterPackMetricPayloads.share>

@inline("starterPack:followAll")
let starterPackFollowAll: event<StarterPackMetricPayloads.followAll>

@inline("starterPack:suggestion:seen")
let starterPackSuggestionSeen: event<StarterPackMetricPayloads.suggestionSeen>

@inline("starterPack:suggestion:press")
let starterPackSuggestionPress: event<StarterPackMetricPayloads.suggestionPress>

@inline("starterPack:delete") let starterPackDelete: event<AppMetricPayloads.empty>
@inline("starterPack:optOut") let starterPackOptOut: event<StarterPackMetricPayloads.optOut>
@inline("starterPack:create") let starterPackCreate: event<StarterPackMetricPayloads.create>

@inline("starterPack:convertToList")
let starterPackConvertToList: event<StarterPackMetricPayloads.convertToList>

@inline("starterPack:ctaPress")
let starterPackCtaPress: event<StarterPackMetricPayloads.starterPack>

@inline("starterPack:opened") let starterPackOpened: event<StarterPackMetricPayloads.starterPack>

@inline("profile:header:suggestedFollowsCard:press")
let profileHeaderSuggestedFollowsCardPress: event<AppMetricPayloads.empty>

@inline("profile:addToStarterPack") let profileAddToStarterPack: event<AppMetricPayloads.empty>
@inline("reportDialog:open") let reportDialogOpen: event<ReportMetricPayloads.dialogOpen>
@inline("reportDialog:close") let reportDialogClose: event<AppMetricPayloads.empty>
@inline("reportDialog:success") let reportDialogSuccess: event<ReportMetricPayloads.success>
@inline("reportDialog:failure") let reportDialogFailure: event<AppMetricPayloads.empty>
@inline("verification:create") let verificationCreate: event<AppMetricPayloads.empty>
@inline("verification:revoke") let verificationRevoke: event<AppMetricPayloads.empty>
@inline("verification:badge:click") let verificationBadgeClick: event<AppMetricPayloads.empty>

@inline("verification:learn-more")
let verificationLearnMore: event<VerificationMetricPayloads.learnMore>

@inline("verification:settings:hideBadges")
let verificationSettingsHideBadges: event<AppMetricPayloads.empty>

@inline("verification:settings:unHideBadges")
let verificationSettingsUnHideBadges: event<AppMetricPayloads.empty>

@inline("profile:associated:germ:click-to-chat")
let profileAssociatedGermClickToChat: event<AppMetricPayloads.empty>

@inline("profile:associated:germ:click-self-info")
let profileAssociatedGermClickSelfInfo: event<AppMetricPayloads.empty>

@inline("profile:associated:germ:self-disconnect")
let profileAssociatedGermSelfDisconnect: event<AppMetricPayloads.empty>

@inline("profile:associated:germ:self-reconnect")
let profileAssociatedGermSelfReconnect: event<AppMetricPayloads.empty>

@inline("profile:links:click") let profileLinksClick: event<ProfileMetricPayloads.linksClick>

@inline("profile:links:impression")
let profileLinksImpression: event<ProfileMetricPayloads.linksImpression>

@inline("profile:edit:open") let profileEditOpen: event<AppMetricPayloads.empty>
@inline("profile:pronouns:save") let profilePronounsSave: event<ProfileMetricPayloads.pronounsSave>

@inline("profile:links:editorOpen")
let profileLinksEditorOpen: event<ProfileMetricPayloads.linksEditorOpen>

@inline("profile:links:add") let profileLinksAdd: event<ProfileMetricPayloads.linksAdd>
@inline("profile:links:remove") let profileLinksRemove: event<ProfileMetricPayloads.linksAdd>
@inline("profile:links:preview") let profileLinksPreview: event<ProfileMetricPayloads.linksClick>

@inline("profile:links:rejected")
let profileLinksRejected: event<ProfileMetricPayloads.linksRejected>

@inline("post:showMore") let postShowMore: event<PostMetricPayloads.postWithPosition>
@inline("post:showLess") let postShowLess: event<PostMetricPayloads.postWithPosition>
@inline("composer:gif:open") let composerGifOpen: event<AppMetricPayloads.empty>
@inline("composer:gif:select") let composerGifSelect: event<AppMetricPayloads.empty>
@inline("composer:image:edit") let composerImageEdit: event<ComposerMetricPayloads.imageEdit>

@inline("composer:threadgate:open")
let composerThreadgateOpen: event<ComposerMetricPayloads.threadgateOpen>

@inline("composer:threadgate:save")
let composerThreadgateSave: event<ComposerMetricPayloads.threadgateSave>

@inline("composer:open") let composerOpen: event<ComposerMetricPayloads.opened>
@inline("draft:save") let draftSave: event<DraftMetricPayloads.save>
@inline("draft:load") let draftLoad: event<DraftMetricPayloads.load>
@inline("draft:delete") let draftDelete: event<DraftMetricPayloads.delete>
@inline("draft:listOpen") let draftListOpen: event<DraftMetricPayloads.listOpen>
@inline("draft:post") let draftPost: event<DraftMetricPayloads.post>
@inline("draft:discard") let draftDiscard: event<DraftMetricPayloads.discard>
@inline("post:create") let postCreate: event<PostMetricPayloads.created>
@inline("thread:create") let threadCreate: event<ThreadMetricPayloads.created>
@inline("post:edit:open") let postEditOpen: event<PostMetricPayloads.editOpen>
@inline("post:edit:save") let postEditSave: event<PostMetricPayloads.editSession>
@inline("post:edit:error") let postEditError: event<PostMetricPayloads.editError>
@inline("post:edit:cancel") let postEditCancel: event<PostMetricPayloads.editSession>
@inline("post:edit:timeUp") let postEditTimeUp: event<PostMetricPayloads.editSession>
@inline("post:editHistory:view") let postEditHistoryView: event<PostMetricPayloads.editHistoryView>
@inline("post:like") let postLike: event<PostMetricPayloads.like>
@inline("post:repost") let postRepost: event<PostMetricPayloads.postReference>
@inline("post:unlike") let postUnlike: event<PostMetricPayloads.postReference>
@inline("post:unrepost") let postUnrepost: event<PostMetricPayloads.postReference>
@inline("post:mute") let postMute: event<PostMetricPayloads.postWithPosition>
@inline("post:unmute") let postUnmute: event<PostMetricPayloads.postWithPosition>
@inline("post:pin") let postPin: event<AppMetricPayloads.empty>
@inline("post:unpin") let postUnpin: event<AppMetricPayloads.empty>
@inline("post:bookmark") let postBookmark: event<PostMetricPayloads.bookmark>
@inline("post:unbookmark") let postUnbookmark: event<PostMetricPayloads.bookmark>
@inline("post:clickReply") let postClickReply: event<PostMetricPayloads.postWithPosition>
@inline("post:clickQuotePost") let postClickQuotePost: event<PostMetricPayloads.postWithPosition>

@inline("post:clickthroughAuthor")
let postClickthroughAuthor: event<PostMetricPayloads.postWithPosition>

@inline("post:clickthroughItem")
let postClickthroughItem: event<PostMetricPayloads.postWithPosition>

@inline("post:clickthroughEmbed")
let postClickthroughEmbed: event<PostMetricPayloads.postWithPosition>

@inline("post:quotes:view") let postQuotesView: event<PostMetricPayloads.quotesView>
@inline("post:view") let postView: event<PostMetricPayloads.view>

@inline("composer:language:suggestLanguage")
let composerLanguageSuggestLanguage: event<ComposerMetricPayloads.languageSuggestion>

@inline("composer:language:acceptSuggestion")
let composerLanguageAcceptSuggestion: event<ComposerMetricPayloads.languageSuggestion>

@inline("composer:language:declineSuggestion")
let composerLanguageDeclineSuggestion: event<ComposerMetricPayloads.languageSuggestion>

@inline("composer:language:replyNudgeAccept")
let composerLanguageReplyNudgeAccept: event<ComposerMetricPayloads.replyNudge>

@inline("composer:language:replyNudgeDecline")
let composerLanguageReplyNudgeDecline: event<ComposerMetricPayloads.replyNudge>

@inline("composer:language:nudgeUser")
let composerLanguageNudgeUser: event<ComposerMetricPayloads.languageSuggestion>

@inline("composer:language:langSelectorPressed")
let composerLanguageLangSelectorPressed: event<ComposerMetricPayloads.languageLangSelectorPressed>

@inline("postMenu:openMuteWordsDialog")
let postMenuOpenMuteWordsDialog: event<PostMetricPayloads.postReference>

@inline("postMenu:muteAccount") let postMenuMuteAccount: event<PostMetricPayloads.postReference>
@inline("postMenu:unmuteAccount") let postMenuUnmuteAccount: event<PostMetricPayloads.postReference>
@inline("postMenu:blockAccount") let postMenuBlockAccount: event<PostMetricPayloads.postReference>
@inline("postMenu:reportPost") let postMenuReportPost: event<PostMetricPayloads.postReference>
@inline("post:share") let postShare: event<PostMetricPayloads.share>

@inline("thread:click:showOtherReplies")
let threadClickShowOtherReplies: event<AppMetricPayloads.empty>

@inline("thread:click:hideReplyForMe") let threadClickHideReplyForMe: event<AppMetricPayloads.empty>

@inline("thread:click:hideReplyForEveryone")
let threadClickHideReplyForEveryone: event<AppMetricPayloads.empty>

@inline("thread:preferences:load") let threadPreferencesLoad: event<dict<unknown>>
@inline("thread:preferences:update") let threadPreferencesUpdate: event<dict<unknown>>
@inline("thread:click:headerMenuOpen") let threadClickHeaderMenuOpen: event<AppMetricPayloads.empty>

@inline("thread:click:editOwnThreadgate")
let threadClickEditOwnThreadgate: event<AppMetricPayloads.empty>

@inline("thread:click:viewSomeoneElsesThreadgate")
let threadClickViewSomeoneElsesThreadgate: event<AppMetricPayloads.empty>

@inline("post:photoEmbed:impression")
let postPhotoEmbedImpression: event<PostMetricPayloads.photoEmbedImpression>

@inline("post:photoEmbed:open") let postPhotoEmbedOpen: event<PostMetricPayloads.photoEmbedOpen>

@inline("post:photoEmbed:carouselSwipe")
let postPhotoEmbedCarouselSwipe: event<PostMetricPayloads.photoEmbedCarouselSwipe>

@inline("post:photoEmbed:lightboxSwipe")
let postPhotoEmbedLightboxSwipe: event<PostMetricPayloads.photoEmbedLightboxSwipe>

@inline("post:likedBy:click") let postLikedByClick: event<AppMetricPayloads.empty>

@inline("web:list:size") let webListSize: event<WebListMetricPayloads.webListSize>
@inline("web:list:longTasks") let webListLongTasks: event<WebListMetricPayloads.webListLongTasks>
@inline("home:feedDisplayed") let homeFeedDisplayed: event<FeedMetricPayloads.homeFeedDisplayed>
@inline("feed:endReached") let feedEndReached: event<FeedMetricPayloads.feedEndReached>
@inline("feed:refresh") let feedRefresh: event<FeedMetricPayloads.feedRefresh>
@inline("feed:save") let feedSave: event<FeedMetricPayloads.plainChange>
@inline("feed:save") let feedSaveFromExplore: event<FeedMetricPayloads.exploreChange>
@inline("feed:unsave") let feedUnsave: event<FeedMetricPayloads.plainChange>
@inline("feed:unsave") let feedUnsaveFromExplore: event<FeedMetricPayloads.exploreChange>
@inline("feed:pin") let feedPin: event<FeedMetricPayloads.plainChange>
@inline("feed:pin") let feedPinFromExplore: event<FeedMetricPayloads.exploreChange>
@inline("feed:unpin") let feedUnpin: event<FeedMetricPayloads.plainChange>
@inline("feed:unpin") let feedUnpinFromExplore: event<FeedMetricPayloads.exploreChange>
@inline("feed:like") let feedLike: event<FeedMetricPayloads.plainChange>
@inline("feed:unlike") let feedUnlike: event<FeedMetricPayloads.plainChange>
@inline("feed:share") let feedShare: event<FeedMetricPayloads.plainChange>
@inline("feed:suggestion:seen") let feedSuggestionSeen: event<FeedMetricPayloads.feedSuggestionSeen>

@inline("feed:suggestion:press")
let feedSuggestionPress: event<FeedMetricPayloads.feedSuggestionSeen>

@inline("feed:clickthrough") let feedClickthrough: event<FeedMetricPayloads.feedClickthrough>
@inline("feed:engaged") let feedEngaged: event<FeedMetricPayloads.feedClickthrough>
@inline("feed:seen") let feedSeen: event<FeedMetricPayloads.feedClickthrough>

@inline("feed:discover:emptyError")
let feedDiscoverEmptyError: event<FeedMetricPayloads.feedDiscoverEmptyError>

@inline("composerPrompt:press") let composerPromptPress: event<AppMetricPayloads.empty>
@inline("composerPrompt:camera:press") let composerPromptCameraPress: event<AppMetricPayloads.empty>

@inline("composerPrompt:gallery:press")
let composerPromptGalleryPress: event<AppMetricPayloads.empty>

@inline("bookmarks:view") let bookmarksView: event<AppMetricPayloads.empty>
@inline("bookmarks:post-clicked") let bookmarksPostClicked: event<AppMetricPayloads.empty>
@inline("profileCard:seen") let profileCardSeen: event<FeedMetricPayloads.profileCardSeen>
@inline("link:clicked") let linkClicked: event<FeedMetricPayloads.linkClicked>

@inline("feed:interstitial:feedCard:press")
let feedInterstitialFeedCardPress: event<AppMetricPayloads.empty>

@inline("desktopFeeds:feed:click")
let desktopFeedsFeedClick: event<FeedMetricPayloads.desktopFeedsFeedClick>

@inline("postViewCounts:show") let postViewCountsShow: event<FeedMetricPayloads.postViewCountsShow>
@inline("postViewCounts:hide") let postViewCountsHide: event<FeedMetricPayloads.postViewCountsShow>

@inline("trendingTopics:show")
let trendingTopicsShow: event<DiscoveryMetricPayloads.trendingTopicsShow>

@inline("trendingTopics:hide")
let trendingTopicsHide: event<DiscoveryMetricPayloads.trendingTopicsHide>

@inline("trendingTopic:seen")
let trendingTopicSeen: event<DiscoveryMetricPayloads.trendingTopicSeen>

@inline("trendingTopic:click")
let trendingTopicClick: event<DiscoveryMetricPayloads.trendingTopicClick>

@inline("trendingWidget:installed") let trendingWidgetInstalled: event<AppMetricPayloads.empty>
@inline("trendingWidget:uninstalled") let trendingWidgetUninstalled: event<AppMetricPayloads.empty>

@inline("trendingWidget:explore:click")
let trendingWidgetExploreClick: event<DiscoveryMetricPayloads.trendingWidgetExploreClick>

@inline("trendingVideos:show")
let trendingVideosShow: event<DiscoveryMetricPayloads.trendingTopicsShow>

@inline("trendingVideos:hide")
let trendingVideosHide: event<DiscoveryMetricPayloads.trendingVideosHide>

@inline("videoCard:click") let videoCardClick: event<DiscoveryMetricPayloads.videoCardClick>

@inline("explore:module:seen")
let exploreModuleSeen: event<DiscoveryMetricPayloads.exploreModuleSeen>

@inline("explore:module:searchButtonPress")
let exploreModuleSearchButtonPress: event<DiscoveryMetricPayloads.exploreModuleSearchButtonPress>

@inline("explore:suggestedAccounts:tabPressed")
let exploreSuggestedAccountsTabPressed: event<
  DiscoveryMetricPayloads.exploreSuggestedAccountsTabPressed,
>

@inline("search:query") let searchQuery: event<SearchMetricPayloads.searchQuery>

@inline("search:results:loaded")
let searchResultsLoaded: event<SearchMetricPayloads.searchResultsLoaded>

@inline("search:result:press") let searchResultPress: event<SearchMetricPayloads.searchResultPress>
@inline("search:recent:press") let searchRecentPress: event<SearchMetricPayloads.searchRecentPress>

@inline("search:recent:clearAll")
let searchRecentClearAll: event<SearchMetricPayloads.searchRecentClearAll>

@inline("search:autocomplete:press")
let searchAutocompletePress: event<SearchMetricPayloads.searchRecentPress>

@inline("search:advanced:press")
let searchAdvancedPress: event<SearchMetricPayloads.searchAdvancedPress>

@inline("search:shareLink:press")
let searchShareLinkPress: event<SearchMetricPayloads.searchAdvancedPress>

@inline("search:addFilter:press")
let searchAddFilterPress: event<SearchMetricPayloads.searchAdvancedPress>

@inline("progressGuide:hide") let progressGuideHide: event<AppMetricPayloads.empty>

@inline("progressGuide:followDialog:open")
let progressGuideFollowDialogOpen: event<AppMetricPayloads.empty>

@inline("live:create") let liveCreate: event<LiveMetricPayloads.liveCreate>
@inline("live:edit") let liveEdit: event<LiveMetricPayloads.liveCreate>
@inline("live:remove") let liveRemove: event<AppMetricPayloads.empty>
@inline("live:card:open") let liveCardOpen: event<LiveMetricPayloads.liveCardOpen>
@inline("live:card:watch") let liveCardWatch: event<LiveMetricPayloads.liveCardWatch>
@inline("live:card:openProfile") let liveCardOpenProfile: event<LiveMetricPayloads.liveCardWatch>
@inline("live:view:profile") let liveViewProfile: event<LiveMetricPayloads.liveCardWatch>
@inline("live:view:post") let liveViewPost: event<LiveMetricPayloads.liveViewPost>

@inline("liveEvents:feedBanner:seen")
let liveEventsFeedBannerSeen: event<LiveMetricPayloads.liveEventsFeedBannerSeen>

@inline("liveEvents:feedBanner:click")
let liveEventsFeedBannerClick: event<LiveMetricPayloads.liveEventsFeedBannerSeen>

@inline("liveEvents:feedBanner:hide")
let liveEventsFeedBannerHide: event<LiveMetricPayloads.liveEventsFeedBannerSeen>

@inline("liveEvents:feedBanner:unhide")
let liveEventsFeedBannerUnhide: event<LiveMetricPayloads.liveEventsFeedBannerSeen>

@inline("liveEvents:hideAllFeedBanners")
let liveEventsHideAllFeedBanners: event<LiveMetricPayloads.liveEventsHideAllFeedBanners>

@inline("liveEvents:unhideAllFeedBanners")
let liveEventsUnhideAllFeedBanners: event<LiveMetricPayloads.liveEventsHideAllFeedBanners>

@inline("tmd:share") let tmdShare: event<AppMetricPayloads.empty>
@inline("tmd:download") let tmdDownload: event<AppMetricPayloads.empty>
@inline("tmd:post") let tmdPost: event<AppMetricPayloads.empty>
@inline("translate") let translate: event<TranslationMetricPayloads.translate>
@inline("translate:result") let translateResult: event<TranslationMetricPayloads.translateResult>

@inline("translate:override")
let translateOverride: event<TranslationMetricPayloads.translateOverride>

@inline("share:press:copyLink")
let sharePressCopyLink: event<ShareMetricPayloads.sharePressCopyLink>

@inline("share:press:nativeShare")
let sharePressNativeShare: event<ShareMetricPayloads.sharePressNativeShare>

@inline("share:nativeShare:result")
let shareNativeShareResult: event<ShareMetricPayloads.shareNativeShareResult>

@inline("share:press:openDmSearch")
let sharePressOpenDmSearch: event<ShareMetricPayloads.sharePressOpenDmSearch>

@inline("share:press:dmSelected")
let sharePressDmSelected: event<ShareMetricPayloads.sharePressOpenDmSearch>

@inline("share:press:recentDm")
let sharePressRecentDm: event<ShareMetricPayloads.sharePressRecentDm>

@inline("share:dm:send") let shareDmSend: event<ShareMetricPayloads.shareDmSend>
@inline("share:press:embed") let sharePressEmbed: event<ShareMetricPayloads.sharePressEmbed>

@inline("share:press:platform")
let sharePressPlatform: event<ShareMetricPayloads.sharePressPlatform>

@inline("share:platform:openFailed")
let sharePlatformOpenFailed: event<ShareMetricPayloads.sharePlatformOpenFailed>

@inline("share:press:postImage")
let sharePressPostImage: event<ShareMetricPayloads.sharePressPostImage>

@inline("share:postImage:share")
let sharePostImageShare: event<ShareMetricPayloads.sharePostImageShare>

@inline("share:postImage:save")
let sharePostImageSave: event<ShareMetricPayloads.sharePostImageShare>

@inline("share:postImage:failed")
let sharePostImageFailed: event<ShareMetricPayloads.sharePostImageFailed>

@inline("embed:standardSite:view")
let embedStandardSiteView: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:article:press")
let embedStandardSiteArticlePress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:article:longPress")
let embedStandardSiteArticleLongPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:publication:press")
let embedStandardSitePublicationPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:publication:longPress")
let embedStandardSitePublicationLongPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:publicationCta:press")
let embedStandardSitePublicationCtaPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:publicationCta:longPress")
let embedStandardSitePublicationCtaLongPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:subscribe:press")
let embedStandardSiteSubscribePress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:subscribe:longPress")
let embedStandardSiteSubscribeLongPress: event<EmbedMetricPayloads.embedStandardSiteView>

@inline("embed:standardSite:authorHandle:press")
let embedStandardSiteAuthorHandlePress: event<
  EmbedMetricPayloads.embedStandardSiteAuthorHandlePress,
>

@inline("video:playback:failed")
let videoPlaybackFailed: event<VideoMetricPayloads.videoPlaybackFailed>

@inline("video:impression") let videoImpression: event<VideoMetricPayloads.videoImpression>

@inline("video:playback:start")
let videoPlaybackStart: event<VideoMetricPayloads.videoPlaybackStart>

@inline("video:playback:duration")
let videoPlaybackDuration: event<VideoMetricPayloads.videoPlaybackDuration>

@inline("externalEmbed:playerActivated")
let externalEmbedPlayerActivated: event<VideoMetricPayloads.externalEmbedPlayerActivated>

@inline("video:upload:picked") let videoUploadPicked: event<VideoMetricPayloads.videoUploadPicked>

@inline("video:upload:compressStarted")
let videoUploadCompressStarted: event<VideoMetricPayloads.videoUploadCompressStarted>

@inline("video:upload:probed") let videoUploadProbed: event<VideoMetricPayloads.videoUploadProbed>

@inline("video:upload:compressCompleted")
let videoUploadCompressCompleted: event<VideoMetricPayloads.videoUploadCompressCompleted>

@inline("video:upload:compressSkipped")
let videoUploadCompressSkipped: event<VideoMetricPayloads.videoUploadCompressSkipped>

@inline("video:upload:compressFailed")
let videoUploadCompressFailed: event<VideoMetricPayloads.videoUploadCompressFailed>

@inline("video:upload:uploadStarted")
let videoUploadUploadStarted: event<VideoMetricPayloads.videoUploadUploadStarted>

@inline("video:upload:uploadCompleted")
let videoUploadUploadCompleted: event<VideoMetricPayloads.videoUploadUploadCompleted>

@inline("video:upload:uploadFailed")
let videoUploadUploadFailed: event<VideoMetricPayloads.videoUploadUploadFailed>

@inline("video:upload:processingStarted")
let videoUploadProcessingStarted: event<VideoMetricPayloads.videoUploadProcessingStarted>

@inline("video:upload:processingCompleted")
let videoUploadProcessingCompleted: event<VideoMetricPayloads.videoUploadProcessingCompleted>

@inline("video:upload:processingFailed")
let videoUploadProcessingFailed: event<VideoMetricPayloads.videoUploadProcessingFailed>

@inline("video:upload:published")
let videoUploadPublished: event<VideoMetricPayloads.videoUploadPublished>

@inline("video:upload:abandoned")
let videoUploadAbandoned: event<VideoMetricPayloads.videoUploadAbandoned>

@inline("test:all:always") let testAllAlways: event<AppMetricPayloads.empty>
@inline("test:all:sometimes") let testAllSometimes: event<AppMetricPayloads.empty>

@inline("test:all:boosted_by_gate1")
let testAllBoostedByGate1: event<MiscMetricPayloads.testAllBoostedByGate1>

@inline("test:all:boosted_by_gate2")
let testAllBoostedByGate2: event<MiscMetricPayloads.testAllBoostedByGate2>

@inline("test:all:boosted_by_both")
let testAllBoostedByBoth: event<MiscMetricPayloads.testAllBoostedByBoth>

@inline("test:gate1:always") let testGate1Always: event<AppMetricPayloads.empty>
@inline("test:gate1:sometimes") let testGate1Sometimes: event<AppMetricPayloads.empty>
@inline("test:gate2:always") let testGate2Always: event<AppMetricPayloads.empty>
@inline("test:gate2:sometimes") let testGate2Sometimes: event<AppMetricPayloads.empty>

@inline("moderation:subscribedToLabeler")
let moderationSubscribedToLabeler: event<AppMetricPayloads.empty>

@inline("moderation:unsubscribedFromLabeler")
let moderationUnsubscribedFromLabeler: event<AppMetricPayloads.empty>

@inline("moderation:changeLabelPreference")
let moderationChangeLabelPreference: event<ModerationMetricPayloads.moderationChangeLabelPreference>

@inline("moderation:subscribedToList")
let moderationSubscribedToList: event<ModerationMetricPayloads.moderationSubscribedToList>

@inline("moderation:unsubscribedFromList")
let moderationUnsubscribedFromList: event<ModerationMetricPayloads.moderationSubscribedToList>

@inline("moderation:inbox:view")
let moderationInboxView: event<ModerationMetricPayloads.moderationInboxView>

@inline("moderation:inbox:filter")
let moderationInboxFilter: event<ModerationMetricPayloads.moderationInboxFilter>

@inline("moderation:inbox:markAllAsRead")
let moderationInboxMarkAllAsRead: event<ModerationMetricPayloads.moderationInboxView>

@inline("moderation:inbox:viewAccountStatus")
let moderationInboxViewAccountStatus: event<
  ModerationMetricPayloads.moderationInboxViewAccountStatus,
>

@inline("moderation:inbox:viewReport") let moderationInboxViewReport: event<AppMetricPayloads.empty>
@inline("moderation:inbox:viewNotice") let moderationInboxViewNotice: event<AppMetricPayloads.empty>

@inline("moderation:inbox:startAppeal")
let moderationInboxStartAppeal: event<ModerationMetricPayloads.moderationInboxStartAppeal>

@inline("moderation:inbox:submitAppeal")
let moderationInboxSubmitAppeal: event<ModerationMetricPayloads.moderationInboxStartAppeal>

@inline("bot:label:toggle") let botLabelToggle: event<ModerationMetricPayloads.botLabelToggle>
@inline("bot:badge:click") let botBadgeClick: event<AppMetricPayloads.empty>

@inline("contentVisibility:algorithmicRecommendations:change")
let contentVisibilityAlgorithmicRecommendationsChange: event<
  ModerationMetricPayloads.contentVisibilityAlgorithmicRecommendationsChange,
>

@inline("activitySubscription:enable")
let activitySubscriptionEnable: event<PreferenceMetricPayloads.activitySubscriptionEnable>

@inline("activitySubscription:disable")
let activitySubscriptionDisable: event<AppMetricPayloads.empty>

@inline("activityPreference:changeChannels")
let activityPreferenceChangeChannels: event<
  PreferenceMetricPayloads.activityPreferenceChangeChannels,
>

@inline("activityPreference:changeFilter")
let activityPreferenceChangeFilter: event<PreferenceMetricPayloads.activityPreferenceChangeFilter>

@inline("blockedGeoOverlay:shown") let blockedGeoOverlayShown: event<AppMetricPayloads.empty>
@inline("atmosphere:info:press") let atmosphereInfoPress: event<AppMetricPayloads.empty>

@inline("atmosphere:feedback:open")
let atmosphereFeedbackOpen: event<AtmosphereMetricTypes.feedbackOpen>

@inline("atmosphere:tab:displayed")
let atmosphereTabDisplayed: event<AtmosphereMetricTypes.tabDisplayed>

@inline("atmosphere:tab:duration")
let atmosphereTabDuration: event<AtmosphereMetricTypes.tabDuration>

@inline("atmosphere:content:loaded") let atmosphereContentLoaded: event<AtmosphereMetricTypes.load>

@inline("atmosphere:content:refresh")
let atmosphereContentRefresh: event<AtmosphereMetricTypes.context>

@inline("atmosphere:content:impression")
let atmosphereContentImpression: event<AtmosphereMetricTypes.contentContext>

@inline("atmosphere:content:press")
let atmosphereContentPress: event<AtmosphereMetricTypes.contentContext>

@inline("atmosphere:content:action")
let atmosphereContentAction: event<AtmosphereMetricTypes.contentAction>

@inline("atmosphere:list:pageLoaded")
let atmosphereListPageLoaded: event<AtmosphereMetricTypes.pageLoaded>

@inline("atmosphere:menu:opened") let atmosphereMenuOpened: event<AtmosphereMetricTypes.menuOpened>

@inline("atmosphere:menu:action")
let atmosphereMenuAction: event<AtmosphereMetricTypes.menuActionPayload>

@inline("atmosphere:profile:press")
let atmosphereProfilePress: event<AtmosphereMetricTypes.profilePress>

@inline("atmosphere:activity:group:viewAll")
let atmosphereActivityGroupViewAll: event<AtmosphereMetricTypes.groupViewAll>

@inline("atmosphere:interstitial:seen")
let atmosphereInterstitialSeen: event<AtmosphereMetricTypes.interstitialSeen>

@inline("atmosphere:interstitial:liveNow:seen")
let atmosphereInterstitialLiveNowSeen: event<AtmosphereMetricTypes.liveNowSeenContext>

@inline("atmosphere:interstitial:featuredApps:seeMore")
let atmosphereInterstitialFeaturedAppsSeeMore: event<AtmosphereMetricTypes.context>

@inline("atmosphere:appCard:detailsOpened")
let atmosphereAppCardDetailsOpened: event<AtmosphereMetricTypes.appContext>

@inline("atmosphere:appDialog:websitePressed")
let atmosphereAppDialogWebsitePressed: event<AtmosphereMetricTypes.appContext>

@inline("atmosphere:appDialog:profilePressed")
let atmosphereAppDialogProfilePressed: event<AtmosphereMetricTypes.appContext>

@inline("atmosphere:appsTab:categorySelected")
let atmosphereAppsTabCategorySelected: event<AtmosphereMetricTypes.categorySelected>

@inline("geo:debug") let geoDebug: event<AppMetricPayloads.empty>
@inline("appQrCard:seen") let appQrCardSeen: event<PreferenceMetricPayloads.appQrCardSeen>
@inline("appQrCard:dismiss") let appQrCardDismiss: event<PreferenceMetricPayloads.appQrCardSeen>
@inline("appQrCard:open") let appQrCardOpen: event<PreferenceMetricPayloads.appQrCardSeen>

@inline("appQrCard:storeRedirect")
let appQrCardStoreRedirect: event<PreferenceMetricPayloads.appQrCardStoreRedirect>

@inline("appQrCard:install") let appQrCardInstall: event<PreferenceMetricPayloads.appQrCardSeen>

@inline("betaFeatures:toggle")
let betaFeaturesToggle: event<PreferenceMetricPayloads.betaFeaturesToggle>

@inline("betaFeatures:feedback:open")
let betaFeaturesFeedbackOpen: event<PreferenceMetricPayloads.betaFeaturesFeedbackOpen>

@inline("betaFeatures:feedback:submit")
let betaFeaturesFeedbackSubmit: event<PreferenceMetricPayloads.betaFeaturesFeedbackSubmit>
