type emptyProps = {}
type story = {id: string, title: string, component: React.component<emptyProps>}
type group = {title: string, stories: array<story>}

// Literal dynamic imports preserve Metro dependency discovery. The namespace
// is projected once, exactly as React.lazy expects, without extra awaits.
@val
external theming: @as("#/view/screens/Storybook/ThemingStory") _ => promise<
  React.dynamicallyImportedModule<emptyProps>,
> = "import"

@val
external typography: @as("#/view/screens/Storybook/StorybookTypography") _ => promise<
  {@as("Typography") component: React.component<emptyProps>},
> = "import"

@val
external emojiFallback: @as("#/view/screens/Storybook/EmojiFallback") _ => promise<
  {@as("EmojiFallback") component: React.component<emptyProps>},
> = "import"

@val
external spacing: @as("#/view/screens/Storybook/Spacing") _ => promise<
  {@as("Spacing") component: React.component<emptyProps>},
> = "import"

@val
external shadows: @as("#/view/screens/Storybook/Shadows") _ => promise<
  {@as("Shadows") component: React.component<emptyProps>},
> = "import"

@val
external icons: @as("#/view/screens/Storybook/StorybookIcons") _ => promise<
  {@as("Icons") component: React.component<emptyProps>},
> = "import"

@val
external breakpoints: @as("#/view/screens/Storybook/StorybookBreakpoints") _ => promise<
  {@as("Breakpoints") component: React.component<emptyProps>},
> = "import"

@val
external buttons: @as("#/view/screens/Storybook/Buttons") _ => promise<
  {@as("Buttons") component: React.component<emptyProps>},
> = "import"

@val
external forms: @as("#/view/screens/Storybook/Forms") _ => promise<
  {@as("Forms") component: React.component<emptyProps>},
> = "import"

@val
external links: @as("#/view/screens/Storybook/StorybookLinks") _ => promise<
  {@as("Links") component: React.component<emptyProps>},
> = "import"

@val
external profileBadges: @as("#/view/screens/Storybook/StorybookProfileBadges") _ => promise<
  {@as("ProfileBadges") component: React.component<emptyProps>},
> = "import"

@val
external gallery: @as("#/components/Gallery/GalleryStorybook") _ => promise<
  {@as("GalleryStorybook") component: React.component<emptyProps>},
> = "import"

@val
external atmosphereDocument: @as(
  "#/components/atmosphere/standardSite/AtmosphereStandardSiteStorybook"
) _ => promise<{@as("DocumentStorybook") component: React.component<emptyProps>}> = "import"

@val
external atmospherePublication: @as(
  "#/components/atmosphere/standardSite/AtmosphereStandardSiteStorybook"
) _ => promise<{@as("PublicationStorybook") component: React.component<emptyProps>}> = "import"

@val
external atmospherePhotoCard: @as(
  "#/components/atmosphere/PhotoCard/AtmospherePhotoStorybook"
) _ => promise<{@as("PhotoCardStorybook") component: React.component<emptyProps>}> = "import"

@val
external atmosphereFacePile: @as(
  "#/components/atmosphere/FacePile/AtmosphereFacePileStorybook"
) _ => promise<{@as("FacePileStorybook") component: React.component<emptyProps>}> = "import"

@val
external atmosphereDialogs: @as(
  "#/components/atmosphere/dialogs/AtmosphereDialogsStorybook"
) _ => promise<{@as("AtmosphereDialogsStorybook") component: React.component<emptyProps>}> =
  "import"

@val
external atmosphereAppListing: @as(
  "#/components/atmosphere/apps/AtmosphereAppsStorybook"
) _ => promise<{@as("AppListingStorybook") component: React.component<emptyProps>}> = "import"

@val
external atmosphereFeaturedAppCards: @as(
  "#/components/atmosphere/apps/AtmosphereAppsStorybook"
) _ => promise<{@as("AppFeaturedCardStorybook") component: React.component<emptyProps>}> = "import"

@val
external newPostsPill: @as("#/view/screens/Storybook/StorybookNewPostsPill") _ => promise<
  {@as("NewPostsPill") component: React.component<emptyProps>},
> = "import"

@val
external toasts: @as("#/view/screens/Storybook/Toasts") _ => promise<
  {@as("Toasts") component: React.component<emptyProps>},
> = "import"

@val
external tooltips: @as("#/view/screens/Storybook/Tooltips") _ => promise<
  {@as("Tooltips") component: React.component<emptyProps>},
> = "import"

@val
external dialogs: @as("#/view/screens/Storybook/StorybookDialogs") _ => promise<
  {@as("Dialogs") component: React.component<emptyProps>},
> = "import"

@val
external menus: @as("#/view/screens/Storybook/Menus") _ => promise<
  {@as("Menus") component: React.component<emptyProps>},
> = "import"

@val
external admonitions: @as("#/view/screens/Storybook/Admonitions") _ => promise<
  {@as("Admonitions") component: React.component<emptyProps>},
> = "import"

@val
external inviteFriends: @as("#/view/screens/Storybook/InviteFriendsStory") _ => promise<
  React.dynamicallyImportedModule<emptyProps>,
> = "import"

@val
external nativeSplash: @as("#/view/screens/Storybook/StorybookSplash") _ => promise<
  {@as("Splash") component: React.component<emptyProps>},
> = "import"

@val
external notifications: @as("#/view/screens/Storybook/StorybookNotifications") _ => promise<
  {@as("Notifications") component: React.component<emptyProps>},
> = "import"

@val
external pollCard: @as("#/features/polls/PollStorybook") _ => promise<
  {@as("PollCardStorybook") component: React.component<emptyProps>},
> = "import"

@val
external postImage: @as("#/features/postImage/Storybook") _ => promise<
  {@as("PostImageStorybook") component: React.component<emptyProps>},
> = "import"

@val
external settings: @as("#/view/screens/Storybook/StorybookSettings") _ => promise<
  {@as("Settings") component: React.component<emptyProps>},
> = "import"

@val
external haptics: @as("#/view/screens/Storybook/StorybookHaptics") _ => promise<
  {@as("Haptics") component: React.component<emptyProps>},
> = "import"

@val
external sharePlatforms: @as("#/view/screens/Storybook/SharePlatforms") _ => promise<
  {@as("SharePlatforms") component: React.component<emptyProps>},
> = "import"

@val
external sharedPreferences: @as("#/screens/E2E/SharedPreferencesTesterScreen") _ => promise<
  {@as("SharedPreferencesTester") component: React.component<emptyProps>},
> = "import"

@val
external gpsLocation: @as("#/view/screens/Storybook/LocationStory") _ => promise<
  React.dynamicallyImportedModule<emptyProps>,
> = "import"

@val
external containedList: @as("#/view/screens/Storybook/ListContained") _ => promise<
  {@as("ListContained") component: React.component<emptyProps>},
> = "import"

let story = (~id, ~title, load) => {id, title, component: ReactElements.lazyModule(load)}

let storyGroups: array<group> = [
  {
    title: "Foundations",
    stories: [
      story(~id="theming", ~title="Theming", () => theming()),
      story(~id="typography", ~title="Typography", () =>
        typography()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="emoji-fallback", ~title="Emoji fallback", () =>
        emojiFallback()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="spacing", ~title="Spacing", () =>
        spacing()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="shadows", ~title="Shadows", () =>
        shadows()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="icons", ~title="Icons", () =>
        icons()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="breakpoints", ~title="Breakpoints", () =>
        breakpoints()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
    ],
  },
  {
    title: "Components",
    stories: [
      story(~id="buttons", ~title="Buttons", () =>
        buttons()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="forms", ~title="Forms", () =>
        forms()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="links", ~title="Links", () =>
        links()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="profile-badges", ~title="Profile badges", () =>
        profileBadges()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="gallery", ~title="Gallery", () =>
        gallery()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
    ],
  },
  {
    title: "Atmosphere",
    stories: [
      story(~id="atmosphere-document", ~title="Document", () =>
        atmosphereDocument()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-publication", ~title="Publication", () =>
        atmospherePublication()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-photo-card", ~title="Photo card", () =>
        atmospherePhotoCard()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-face-pile", ~title="Face pile", () =>
        atmosphereFacePile()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-dialogs", ~title="Dialogs", () =>
        atmosphereDialogs()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-app-listing", ~title="App listing", () =>
        atmosphereAppListing()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="atmosphere-featured-app-cards", ~title="App cards", () =>
        atmosphereFeaturedAppCards()->Promise.thenResolve(module_ => {
          React.default: module_.component,
        })
      ),
    ],
  },
  {
    title: "Overlays & feedback",
    stories: [
      story(~id="new-posts-pill", ~title="New posts pill", () =>
        newPostsPill()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="toasts", ~title="Toasts", () =>
        toasts()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="tooltips", ~title="Tooltips", () =>
        tooltips()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="dialogs", ~title="Dialogs", () =>
        dialogs()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="menus", ~title="Menus", () =>
        menus()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="admonitions", ~title="Admonitions", () =>
        admonitions()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="invite-friends", ~title="Invite friends", () => inviteFriends()),
    ],
  },
  {
    title: "Screens & patterns",
    stories: [
      story(~id="native-splash", ~title="Native splash", () =>
        nativeSplash()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="notifications", ~title="Notifications", () =>
        notifications()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="poll-card", ~title="Poll card", () =>
        pollCard()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="post-image", ~title="Post image", () =>
        postImage()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="settings", ~title="Settings", () =>
        settings()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
    ],
  },
  {
    title: "Device & tools",
    stories: [
      story(~id="haptics", ~title="Haptics", () =>
        haptics()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="share-platforms", ~title="Share platforms", () =>
        sharePlatforms()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="shared-preferences", ~title="Shared preferences", () =>
        sharedPreferences()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
      story(~id="gps-location", ~title="GPS location", () => gpsLocation()),
      story(~id="contained-list", ~title="Contained list", () =>
        containedList()->Promise.thenResolve(module_ => {React.default: module_.component})
      ),
    ],
  },
]

let \"STORY_GROUPS" = storyGroups

let findStory = storyId =>
  storyGroups
  ->Array.flatMap(group => group.stories)
  ->Array.find(story => Some(story.id) === storyId)
