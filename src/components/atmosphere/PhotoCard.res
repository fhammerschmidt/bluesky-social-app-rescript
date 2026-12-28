module Style = NativeStyle

module Link = {
  type props = {
    to: string,
    preferNativeApp: bool,
    disableMismatchWarning: bool,
    accessibilityHint: string,
    onPress?: unit => unit,
    testID: string,
    label: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Avatar = {
  type props = {
    @as("type") kind: [#user],
    size: float,
    avatar: Nullable.t<string>,
    moderation: option<ProfileModeration.ui>,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module Author = {
  @react.component
  let make = (~profile) => {
    let theme = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let moderation = moderationOpts->Option.map(opts => ProfileModeration.moderate(profile, opts))
    let handle = Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None)
    let name = AtmosphereContent.getProfileName(profile, moderationOpts)
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}>
      <Avatar
        kind=#user
        size=24.0
        avatar={ProfileModeration.avatar(profile)}
        moderation={moderation->Option.map(decision => ProfileModeration.ui(decision, "avatar"))}
      />
      <RescriptUi.Text
        testID="photoCardAuthor"
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flexShrink,
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text),
        ])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontBold])}>
          {React.string(name)}
        </RescriptUi.Text>
        {switch ProfileModeration.displayName(profile) {
        | Some(displayName) if displayName !== "" =>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.contrast800(theme.palette))}),
            ])}
          >
            {React.string(" " ++ handle)}
          </RescriptUi.Text>
        | _ => ReactElements.undefined
        }}
      </RescriptUi.Text>
    </NativeView>
  }
}

module PhotoStack = {
  @react.component
  let make = (~images: array<AtmosphereContent.galleryImage>, ~photoCount) => {
    let theme = RescriptUi.useTheme()
    let reducedMotion = Reanimated.useReducedMotion()
    let (spread, setSpread) = React.useState(() => false)
    let previews = images->Array.slice(~start=1, ~end=4)
    let remaining = Math.max(0.0, photoCount - 1.0 - Int.toFloat(Array.length(previews)))
    let tileCount = Array.length(previews) + (remaining > 0.0 ? 1 : 0)
    if tileCount === 0 {
      React.null
    } else {
      let tileStyle = (index, rotate) => {
        let fromRight = tileCount - 1 - index
        Style.Array([
          RescriptUi.absolute,
          RescriptUi.overflowHidden,
          RescriptUi.roundedSm,
          Style.Object(
            dict{
              "left": JsValue.toUnknown(index * 14),
              "width": JsValue.toUnknown(32.0),
              "height": JsValue.toUnknown(32.0),
              "borderWidth": JsValue.toUnknown(2.0),
              "borderColor": JsValue.toUnknown(RescriptUi.white(theme.palette)),
              "transform": JsValue.toUnknown([
                dict{"translateX": JsValue.toUnknown(spread ? -Int.toFloat(fromRight) * 6.0 : 0.0)},
                dict{
                  "rotate": JsValue.toUnknown(
                    Int.toString(spread ? rotate + 3 - fromRight * 5 : rotate) ++ "deg",
                  ),
                },
              ]),
            },
          ),
          reducedMotion
            ? Style.False
            : RescriptUi.web(
                Style.Object(
                  dict{
                    "transitionProperty": JsValue.toUnknown("transform"),
                    "transitionDuration": JsValue.toUnknown("300ms"),
                    "transitionTimingFunction": JsValue.toUnknown(
                      "cubic-bezier(0.34, 1.4, 0.64, 1)",
                    ),
                  },
                ),
              ),
        ])
      }
      <NativeView
        testID="photoCardStack"
        accessible=false
        accessibilityElementsHidden=true
        importantForAccessibility=#"no-hide-descendants"
        onPointerEnter=?{AppEnv.isWeb ? Some(_ => setSpread(_ => true)) : None}
        onPointerLeave=?{AppEnv.isWeb ? Some(() => setSpread(_ => false)) : None}
        style={Style.Array([
          RescriptUi.absolute,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(16.0),
              "right": JsValue.toUnknown(16.0),
              "width": JsValue.toUnknown(32 + (tileCount - 1) * 14),
              "height": JsValue.toUnknown(36.0),
            },
          ),
          RescriptUi.native(RescriptUi.pointerEventsNone),
        ])}
      >
        {previews
        ->Array.mapWithIndex((image, index) => {
          let uri = AtmosphereContent.galleryImageThumbnail(image)
          <NativeView
            key={Int.toString(index) ++ ":" ++ uri} style={tileStyle(index, index * 6 - 10)}
          >
            <ExpoImage.Thumbnail
              source={{uri: Nullable.make(uri)}}
              contentFit=#cover
              accessibilityIgnoresInvertColors=true
              style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
            />
          </NativeView>
        })
        ->React.array}
        {remaining > 0.0
          ? <NativeView
              testID="photoCardRemaining"
              style={Style.Array([
                tileStyle(Array.length(previews), 4),
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
                Style.Object(
                  dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast100(theme.palette))},
                ),
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.fontBold,
                  Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.white(theme.palette))}),
                ])}
              >
                {React.string("+")}
                {React.string(Float.toString(remaining))}
              </RescriptUi.Text>
            </NativeView>
          : ReactElements.falseNode}
      </NativeView>
    }
  }
}

@inline(never)
let photosLabel = (l, photoCount) =>
  l(
    Lingui.msg({
      message: Lingui.pluralText(photoCount, {one: "# photo", other: "# photos"}),
      comment: "Number of photos in a gallery, read out by screen readers.",
    }),
  )

@inline(never)
let galleryLabel = (l, view) =>
  l(
    Lingui.msg({
      message: `Open gallery: ${AtmosphereContent.galleryTitle(view)}`,
      comment: "Accessibility label for a link to a photo gallery. {title} is its name, written by its author.",
    }),
  )

@react.component
let make = (
  ~view: AtmosphereContent.galleryView,
  ~variant=#default,
  ~blur=true,
  ~onPressCallback=?,
  ~style=?,
) => {
  let {translate: l} = Lingui.useLingui()
  let theme = RescriptUi.useNamedTheme(#dark)
  let appTheme = RescriptUi.useTheme()
  let {hovered, hoverProps} = UseCardHover.useCardHover()
  let images = AtmosphereContent.getGalleryImages(view)
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let author = AtmosphereContent.getAssociatedProfile(view.associatedProfiles)
  let title = AtmosphereContent.galleryTitle(view)
  let trimmed = AtmosphereContent.galleryDescription(view)->String.trim
  let caption = trimmed === "" ? title : trimmed
  let photoCount = Math.max(
    Int.toFloat(Array.length(images)),
    AtmosphereContent.galleryPhotoCount(view)->Option.getOr(0.0),
  )
  let photosLabel = photosLabel(l, photoCount)
  switch (images[0], author) {
  | (Some(cover), Some(author)) =>
    let uri = AtmosphereContent.galleryUri(view)
    let thumbnail = AtmosphereContent.galleryImageThumbnail(cover)
    let galleryLabel = title !== "" ? galleryLabel(l, view) : l(Lingui.msgTag`Open photo gallery`)
    let label =
      [
        cover.alt->Nullable.toOption->Option.filter(alt => alt !== "")->Option.getOr(galleryLabel),
        photosLabel,
        AtmosphereContent.getProfileName(author, moderationOpts),
        caption,
      ]
      ->Array.filter(x => x !== "")
      ->Array.join(", ")
    let background = RescriptUi.contrast0(theme.palette)
    <RescriptUi.DarkTheme theme=#dark>
      <NativeView
        testID="photoCard"
        onPointerEnter=?{hoverProps->Option.map(p => p.onPointerEnter)}
        onPointerLeave=?{hoverProps->Option.map(p => p.onPointerLeave)}
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.overflowHidden,
          RescriptUi.roundedLg,
          RescriptUi.border,
          Style.Object(appTheme.atoms.bg_contrast_25),
          Style.Object(
            hovered ? appTheme.atoms.border_contrast_medium : appTheme.atoms.border_contrast_low,
          ),
          variant === #compact
            ? Style.Object(
                dict{
                  "aspectRatio": JsValue.toUnknown(12.0 / 5.0),
                  "minHeight": JsValue.toUnknown(200.0),
                },
              )
            : Style.Object(
                dict{
                  "aspectRatio": JsValue.toUnknown(9.0 / 10.0),
                  "minHeight": JsValue.toUnknown(360.0),
                },
              ),
          style->Option.getOr(Style.Undefined),
        ])}
      >
        <Link
          to=uri
          preferNativeApp=true
          disableMismatchWarning=true
          accessibilityHint=""
          onPress=?onPressCallback
          testID="photoCardLink"
          label
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        >
          <NativeView
            testID="photoCardCover" style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
          >
            <ExpoImage.Thumbnail
              source={{uri: Nullable.make(thumbnail)}}
              contentFit=#cover
              accessibilityIgnoresInvertColors=true
              style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
            />
            <PhotoStack images photoCount />
          </NativeView>
          <Blur uri=thumbnail enabled=blur />
          <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.bottom0,
              RescriptUi.left0,
              RescriptUi.right0,
            ])}
          >
            <NativeView
              pointerEvents=#none
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.inset0,
                Style.Object(dict{"top": JsValue.toUnknown(-160.0)}),
              ])}
            >
              <ExpoLinearGradient.Background
                testID="photoCardGradient"
                colors={[0.0, 0.035, 0.15, 0.43, 0.7, 0.75, 0.8]->Array.map(alpha =>
                  RescriptUi.alpha(background, alpha)
                )}
                locations={[0.0, 0.15, 0.3, 0.5, 0.7, 0.85, 1.0]}
                style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
              />
            </NativeView>
            <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pLg])}>
              <Author profile=author />
              {caption !== ""
                ? <RescriptUi.Text
                    numberOfLines=2.0
                    style={Style.Array([
                      RescriptUi.textSm,
                      RescriptUi.leadingSnug,
                      Style.Object(
                        dict{"color": JsValue.toUnknown(RescriptUi.white(theme.palette))},
                      ),
                    ])}
                  >
                    {React.string(caption)}
                  </RescriptUi.Text>
                : ReactElements.falseNode}
              <ActionButton.Spacer />
            </NativeView>
          </NativeView>
        </Link>
        <ActionButton.RowView style={Style.Array([RescriptUi.pxLg, RescriptUi.pbLg])}>
          {React.jsx(LikeButton.make, LikeButton.Favorite({view, testID: "photoCardFavorite"}))}
          <AtmosphereShareMenu item={{uri: uri}} />
          <NativeView
            style={Style.Array([
              RescriptUi.mlAuto,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapSm,
            ])}
          >
            <AppName.ActionRow providerId=?{AtmosphereContent.galleryProviderId(view)} />
            <AtmosphereCardMenu
              variant=#ghost
              kind=#photo
              item={{
                uri,
                associatedRefs: AtmosphereContent.galleryRefs(view),
                providerId: ?AtmosphereContent.galleryProviderId(view),
              }}
              reportableTypes={[AtmosphereRecordIdentity.collectionForKind(#gallery)]}
              author
            />
          </NativeView>
        </ActionButton.RowView>
      </NativeView>
    </RescriptUi.DarkTheme>
  | _ => React.null
  }
}

let \"PhotoCard" = make
