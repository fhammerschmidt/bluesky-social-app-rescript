module U = DraftUi
module Ui = RescriptUi
module D = DraftTypes
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = U.View
module Lingui = Bindings.Lingui

@module("./state/storage")
external loadMediaFromLocal: string => promise<string> = "loadMediaFromLocal"

type logger
@module("./state/logger") external logger: logger = "logger"
@send external debug: (logger, string, dict<unknown>) => unit = "debug"

type loadedImage = {url: string, alt: string}

@module("react")
external useImagesState: array<loadedImage> => (array<loadedImage>, array<loadedImage> => unit) =
  "useState"

@module("react")
external useVideoState: option<string> => (option<string>, string => unit) = "useState"

module MediaPreview = {
  @react.component
  let make = (~post: D.post) => {
    let (loadedImages, setLoadedImages) = useImagesState([])
    let (videoThumbnail, setVideoThumbnail) = useVideoState(None)
    React.useEffect2(() => {
      let loadMedia = async () => {
        switch post.images {
        | Some(images) if images->Array.length > 0 =>
          let loaded = []
          let index = ref(0)
          while index.contents < images->Array.length {
            let image = images->Array.getUnsafe(index.contents)
            index.contents = index.contents + 1
            let alt = V.isTruthy(image.altText) ? image.altText : ""
            try {
              let url = await loadMediaFromLocal(image.localPath)
              loaded->Array.push({url, alt})->ignore
            } catch {
            | _ => ()
            }
          }
          setLoadedImages(loaded)
        | _ => ()
        }
        switch post.video {
        | Some(video) if video.exists && V.isTruthy(video.localPath) =>
          try {
            let url = await loadMediaFromLocal(video.localPath)
            if U.isWeb {
              setVideoThumbnail("yep, there's a video")
            } else {
              logger->debug("generating thumbnail of ", dict{"url": V.toUnknown(url)})
              let thumbnail = await U.getThumbnailAsync(url, {time: 0., quality: 0.2})
              logger->debug("thumbnail generated", dict{"thumbnail": V.toUnknown(thumbnail)})
              setVideoThumbnail(thumbnail.uri)
            }
          } catch {
          | _ => ()
          }
        | _ => ()
        }
      }
      loadMedia()->ignore
      None
    }, (post.images, post.video))
    if loadedImages->Array.length == 0 && post.gif->Option.isNone && post.video->Option.isNone {
      React.null
    } else {
      <View
        style={Style.Array([
          Ui.flexRow,
          U.flexWrap,
          Style.Object(dict{"marginLeft": V.toUnknown(-4.), "marginRight": V.toUnknown(-4.)}),
        ])}
      >
        {loadedImages
        ->Array.mapWithIndex((image, i) =>
          <View
            key={Int.toString(i)}
            style={Style.Array([U.p2xs, Style.Object(dict{"width": V.toUnknown("20%")})])}
          >
            <U.Media.ImageItem thumbnail=image.url alt=image.alt maxWidth=999. />
          </View>
        )
        ->React.array}
        {switch post.gif {
        | Some(gif) => <U.Media.GifItem thumbnail=gif.url alt=gif.alt />
        | None => React.null
        }}
        {switch (post.video, videoThumbnail) {
        | (Some(video), Some(thumbnail)) if V.isTruthy(thumbnail) =>
          <U.Media.VideoItem thumbnail={U.isWeb ? None : Some(thumbnail)} alt=video.altText />
        | _ => React.null
        }}
      </View>
    }
  }
}

module MetadataTag = {
  @react.component
  let make = (~display=#info, ~icon: TEMPLATE.icon, ~text) => {
    let t = Ui.useTheme()
    let color = switch display {
    | #info => t.atoms.text_contrast_medium->Ui.color
    | #warning =>
      U.select(
        t->U.themeName,
        {light: "#C99A00", dark: t.palette->U.yellow, dim: t.palette->U.yellow},
      )
    }
    <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs])}>
      {React.jsx(icon, dict{"size": V.toUnknown("sm"), "fill": V.toUnknown(color)})}
      <Ui.Text
        style={Style.Array([
          Ui.textSm,
          Ui.leadingTight,
          Style.Object(dict{"color": V.toUnknown(color)}),
        ])}
      >
        {React.string(text)}
      </Ui.Text>
    </View>
  }
}

type props = {draft: D.summary, onSelect: D.summary => unit, onDelete: D.summary => unit}

let \"DraftItem" = ({draft, onSelect, onDelete}: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let discardPromptControl = U.usePromptControl()
  let post = draft.posts->Array.getUnsafe(0)
  let mediaExistsOnOtherDevice =
    !draft.meta.isOriginatingDevice && draft.meta.hasMissingMedia->Option.getOr(false)
  let mediaIsMissing =
    draft.meta.isOriginatingDevice && draft.meta.hasMissingMedia->Option.getOr(false)
  let hasMetadata = draft.meta.replyCount > 0. || mediaExistsOnOtherDevice || draft.meta.hasQuotes
  let isUnknownDevice = React.useMemo1(() => {
    let raw = draft.draft->D.deviceName
    raw === Some(U.fallbackIos) || raw === Some(U.fallbackAndroid) || raw === Some(U.fallbackWeb)
  }, [draft])
  let handleDelete = React.useCallback2(() => onDelete(draft), (onDelete, draft))
  <>
    <View style={Style.Array([Ui.relative])}>
      <U.Pressable
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "Open draft"}))}
        accessibilityHint={l(Lingui.msg({message: "Opens this draft in the composer"}))}
        onPress={() => onSelect(draft)}
        style={interaction => Style.Array([
          Ui.roundedMd,
          Ui.border,
          Style.Object(t.atoms->U.shadowSm),
          Style.Object(
            interaction.pressed || interaction.hovered
              ? t.atoms->U.borderContrastMedium
              : t.atoms.border_contrast_low,
          ),
          Style.Object(
            dict{
              "backgroundColor": V.toUnknown(
                U.select(
                  t->U.themeName,
                  {
                    light: t.atoms.bg->Ui.backgroundColor,
                    dark: t.atoms.bg_contrast_25->Ui.backgroundColor,
                    dim: t.atoms.bg_contrast_25->Ui.backgroundColor,
                  },
                ),
              ),
            },
          ),
        ])}
      >
        <View
          style={Style.Array([
            Ui.roundedMd,
            Ui.overflowHidden,
            U.pLg,
            Ui.pbMd,
            Ui.gapSm,
            Style.Object(dict{"paddingTop": V.toUnknown(20. +. U.ptMd->U.paddingTop)}),
          ])}
        >
          {post.text->String.trim->String.length > 0
            ? <U.RichText
                style={Style.Array([Ui.textMd, Ui.leadingSnug, U.pointerEventsNone])}
                numberOfLines=8.
                value=post.text
                enableTags=true
                disableMentionFacetValidation=true
              />
            : React.null}
          {!mediaExistsOnOtherDevice ? <MediaPreview post /> : React.null}
          {hasMetadata
            ? <View style={Style.Array([Ui.gapXs])}>
                {mediaExistsOnOtherDevice
                  ? <MetadataTag
                      icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
                      text={isUnknownDevice
                        ? l(Lingui.msg({message: "Media stored on another device"}))
                        : l(
                            Lingui.msg({
                              message: U.optionalStringMacroTemplate`Media stored on ${draft.draft->D.deviceName}`,
                              comment: `Example: "Media stored on John's iPhone"`,
                            }),
                          )}
                    />
                  : React.null}
                {mediaIsMissing
                  ? <MetadataTag
                      display=#warning
                      icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
                      text={l(Lingui.msg({message: "Missing media"}))}
                    />
                  : React.null}
                {draft.meta.hasQuotes
                  ? <MetadataTag
                      icon=SvgIconQuote.\"CloseQuote_Stroke2_Corner0_Rounded"
                      text={l(Lingui.msg({message: "Quote post"}))}
                    />
                  : React.null}
                {draft.meta.replyCount > 0.
                  ? <MetadataTag
                      icon=SvgIconCirclePlus.\"CirclePlus_Stroke2_Corner0_Rounded"
                      text={Lingui.pluralText(
                        draft.meta.replyCount,
                        {one: "1 more post", other: "# more posts"},
                      )}
                    />
                  : React.null}
              </View>
            : React.null}
        </View>
      </U.Pressable>
      <View
        pointerEvents=#none
        style={Style.Array([
          Ui.absolute,
          U.pointerEventsNone,
          Style.Object(
            dict{
              "top": V.toUnknown(U.ptMd->U.paddingTop),
              "left": V.toUnknown(U.plLg->U.paddingLeft),
            },
          ),
        ])}
      >
        <TimeElapsed timestamp=draft.updatedAt>
          {({timeElapsed}) =>
            <Ui.Text
              style={Style.Array([
                Ui.textSm,
                Style.Object(t.atoms.text_contrast_medium),
                Ui.leadingTight,
              ])}
              numberOfLines=1.
            >
              {React.string(timeElapsed)}
            </Ui.Text>}
        </TimeElapsed>
      </View>
      <View
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "top": V.toUnknown(U.ptMd->U.paddingTop),
              "right": V.toUnknown(U.prMd->U.paddingRight),
            },
          ),
        ])}
      >
        <U.MenuButton
          label={l(Lingui.msg({message: "More options"}))}
          hitSlop=8.
          onPress={e => {
            Ui.stopPropagation(e)
            discardPromptControl->BadgeUi.openDialog
          }}
          style={Style.Array([
            U.pointer,
            Ui.roundedFull,
            Style.Object(dict{"height": V.toUnknown(20.), "width": V.toUnknown(20.)}),
          ])}
        >
          {interaction => <>
            <View
              style={Style.Array([
                Ui.absolute,
                Ui.roundedFull,
                Style.Object(
                  dict{
                    "top": V.toUnknown(-4.),
                    "bottom": V.toUnknown(-4.),
                    "left": V.toUnknown(-4.),
                    "right": V.toUnknown(-4.),
                    "backgroundColor": V.toUnknown(
                      interaction.pressed || interaction.hovered
                        ? U.select(
                            t->U.themeName,
                            {
                              light: t.atoms->U.bgContrast50->Ui.backgroundColor,
                              dark: t.atoms.bg_contrast_100->Ui.backgroundColor,
                              dim: t.atoms.bg_contrast_100->Ui.backgroundColor,
                            },
                          )
                        : "transparent",
                    ),
                  },
                ),
              ])}
            />
            {React.jsx(
              SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
              dict{
                "width": V.toUnknown(16.),
                "fill": V.toUnknown(t.atoms->U.textContrastLow->Ui.color),
                "style": V.toUnknown(Style.Array([Ui.z20])),
              },
            )}
          </>}
        </U.MenuButton>
      </View>
    </View>
    <U.Prompt.Basic
      control=discardPromptControl
      title={l(Lingui.msg({message: "Discard draft?"}))}
      description={l(Lingui.msg({message: "This draft will be permanently deleted."}))}
      onConfirm=handleDelete
      confirmButtonCta={l(Lingui.msg({message: "Discard"}))}
      confirmButtonColor=#negative
    />
  </>
}

let \"DraftItem" = React.component(\"DraftItem")
let make = \"DraftItem"
