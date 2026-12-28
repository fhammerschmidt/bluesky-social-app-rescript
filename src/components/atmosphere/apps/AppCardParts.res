module Style = NativeStyle

let categoryLabel = (categories: array<AtmosphereAppCategories.category>, category) =>
  categories->Array.find(c => Some(c.key) === category)->Option.map(c => c.label)

module Identity = {
  @react.component
  let make = (~app: UseAtmosphereAppsQuery.app, ~size=#lg) => {
    let theme = RescriptUi.useTheme()
    let categories = AtmosphereAppCategories.useAtmosphereAppCategories()
    let category = categoryLabel(categories, app.category)
    let (logoSize, titleStyle) = switch size {
    | #sm => (48.0, RescriptUi.textLg)
    | #lg => (64.0, RescriptUi.text2xl)
    }
    let dimensions = Style.Object(
      dict{"width": JsValue.toUnknown(logoSize), "height": JsValue.toUnknown(logoSize)},
    )
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}>
      {switch app.logo {
      | Some(logo) if logo !== "" =>
        <NativeView style={Style.Array([RescriptUi.relative, dimensions])}>
          <ExpoImage.StringSource
            source=logo
            contentFit=#cover
            style={Style.Array([RescriptUi.roundedLg, dimensions])}
            accessible=false
          />
          <MediaInsetBorder style=RescriptUi.roundedLg />
        </NativeView>
      | _ => ReactElements.undefined
      }}
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Array([RescriptUi.fontBold, RescriptUi.leadingSnug, titleStyle])}
        >
          {React.string(app.title)}
        </RescriptUi.Text>
        {switch category {
        | Some(label) if label !== "" =>
          <RescriptUi.Text
            numberOfLines=1.0
            style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {React.string(label)}
          </RescriptUi.Text>
        | _ => ReactElements.undefined
        }}
      </NativeView>
    </NativeView>
  }
}

module Followers = {
  // Only called after the SDK count has been checked for null/undefined.
  @get external rawCount: ProfileModeration.view => float = "followersCount"

  @inline(never)
  let countLabel = profile =>
    Lingui.trans(
      Lingui.msg({
        message: `${Lingui.pluralText(
            rawCount(profile),
            {one: "# follower on Bluesky", other: "# followers on Bluesky"},
          )}`,
      }),
    )

  @react.component
  let make = (
    ~profile: Nullable.t<ProfileModeration.view>=Nullable.undefined,
    ~size=#md,
    ~color=?,
    ~borderColor=?,
  ) => {
    let theme = RescriptUi.useTheme()
    let profile = profile->Nullable.toOption
    let followers =
      profile
      ->Option.flatMap(p => ProfileModeration.viewer(p)->Nullable.toOption)
      ->Option.flatMap(v => ProfileModeration.knownFollowers(v)->Nullable.toOption)
      ->Option.mapOr([], ProfileModeration.followers)
    let count = profile->Option.flatMap(p => ProfileModeration.followersCount(p)->Nullable.toOption)
    if count->Option.isNone && Array.length(followers) === 0 {
      React.null
    } else {
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
      >
        {Array.length(followers) > 0
          ? <AvatarStack
              profiles={followers->Array.slice(~start=0, ~end=3)}
              size=18.0
              backgroundColor=?borderColor
            />
          : ReactElements.undefined}
        {switch (profile, count) {
        | (Some(profile), Some(_)) =>
          <RescriptUi.Text
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.flexShrink,
              size === #sm ? RescriptUi.textXs : RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
              color->Option.mapOr(Style.Undefined, c => Style.Object(
                dict{"color": JsValue.toUnknown(c)},
              )),
            ])}
          >
            {countLabel(profile)}
          </RescriptUi.Text>
        | _ => ReactElements.undefined
        }}
      </NativeView>
    }
  }
}
