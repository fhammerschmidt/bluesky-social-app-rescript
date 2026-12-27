module Style = NativeStyle

type preferencesInterests = {tags: Nullable.t<array<string>>}
type preferences = {interests: Nullable.t<preferencesInterests>}
type preferencesQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

type suggestionResult = {actors: array<ProfileModeration.view>, recId: option<string>}
type suggestionsOptions = {category: option<string>, limit: float}

type suggestionsQuery = {
  data: Nullable.t<suggestionResult>,
  isFetching: bool,
  error: Nullable.t<unknown>,
}

@module("#/state/queries/trending/useGetSuggestedUsersForSeeMoreQuery")
external useSuggestions: suggestionsOptions => suggestionsQuery =
  "useGetSuggestedUsersForSeeMoreQuery"

type listMethods = AddMembersFlowUi.listMethods
type viewToken = {item: FollowGuideItems.item}
type viewableItems = {viewableItems: array<viewToken>}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (viewableItems => unit) => viewableItems => unit =
  "useNonReactiveCallback"

module Outer = {
  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: {"fullHeight": bool},
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module Handle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module InnerFlatList = {
  type row = {item: FollowGuideItems.item, index: int}

  type props = {
    ref: React.ref<Nullable.t<listMethods>>,
    data: array<FollowGuideItems.item>,
    renderItem: row => React.element,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    stickyHeaderIndices: array<int>,
    keyExtractor: FollowGuideItems.item => string,
    style: Style.t,
    webInnerContentContainerStyle: Style.t,
    webInnerStyle: Style.t,
    keyboardDismissMode: [#"on-drag"],
    scrollIndicatorInsets: {"top": float},
    initialNumToRender: int,
    maxToRenderPerBatch: int,
    onViewableItemsChanged: viewableItems => unit,
    viewabilityConfig: {"itemVisiblePercentThreshold": float},
  }

  @module("#/components/Dialog") external make: React.component<props> = "InnerFlatList"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size?: [#small | #large],
    color?: [#primary | #secondary],
    shape?: [#round],
    variant?: [#ghost | #solid],
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module InteractiveButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Icon = {
  type props = {icon: TEMPLATE.icon, size?: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module CardLink = {
  type props = {
    profile: ProfileModeration.view,
    style: Style.t,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Link"
}

module CardAvatar = {
  type props = {
    disabledPreview: bool,
    profile: ProfileModeration.view,
    moderationOpts: Nullable.t<ProfileModeration.options>,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module CardNameAndHandle = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: Nullable.t<ProfileModeration.options>,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

module FollowButton = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: Nullable.t<ProfileModeration.options>,
    logContext: [#PostOnboardingFindFollows],
    shape: [#round],
    onPress: unit => unit,
    colorInverted: bool,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "FollowButton"
}

module CardDescription = {
  type props = {profile: ProfileModeration.view, numberOfLines: float}
  @module("#/components/ProfileCard") external make: React.component<props> = "Description"
}
