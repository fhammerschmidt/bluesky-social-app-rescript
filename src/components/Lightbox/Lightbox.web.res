module Style = NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Browser = BrowserNavigation
module Sharing = BrowserSharing

type props = {}

type styles = {
  avi: Style.t,
  altScroll: Style.t,
  menuBtn: Style.t,
  closeBtn: Style.t,
  pagerDots: Style.t,
  leftBtn: Style.t,
  rightBtn: Style.t,
  blurredBackdrop: Style.t,
  blurredBackdropHover: Style.t,
}

let styles: styles = NativeApi.StyleSheet.create({
  avi: Style.Object(
    dict{
      "maxWidth": JsValue.toUnknown("calc(min(400px, 100vw))"),
      "maxHeight": JsValue.toUnknown("calc(min(400px, 100vh))"),
      "padding": JsValue.toUnknown(16),
      "boxSizing": JsValue.toUnknown("border-box"),
    },
  ),
  altScroll: Style.Object(
    dict{
      "flexGrow": JsValue.toUnknown(0),
      "flexShrink": JsValue.toUnknown(0),
      "maxHeight": JsValue.toUnknown("50vh"),
    },
  ),
  menuBtn: Style.Object(dict{"top": JsValue.toUnknown(20), "left": JsValue.toUnknown(20)}),
  closeBtn: Style.Object(dict{"top": JsValue.toUnknown(20), "right": JsValue.toUnknown(20)}),
  pagerDots: Style.Object(
    dict{
      "top": JsValue.toUnknown(20),
      "left": JsValue.toUnknown(0),
      "right": JsValue.toUnknown(0),
      "height": JsValue.toUnknown(44),
      "alignItems": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
  leftBtn: Style.Object(
    dict{
      "left": JsValue.toUnknown(20),
      "right": JsValue.toUnknown("auto"),
      "top": JsValue.toUnknown("50%"),
    },
  ),
  rightBtn: Style.Object(
    dict{
      "right": JsValue.toUnknown(20),
      "left": JsValue.toUnknown("auto"),
      "top": JsValue.toUnknown("50%"),
    },
  ),
  blurredBackdrop: Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown("#00000077"),
      "backdropFilter": JsValue.toUnknown("blur(10px)"),
    },
  ),
  blurredBackdropHover: Style.Object(dict{"backgroundColor": JsValue.toUnknown("#00000088")}),
})

module Backdrop = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Backdrop"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module NavButton = {
  type props = {
    onPress: unit => unit,
    style: Style.t,
    hoverStyle: Style.t,
    color: [#secondary],
    label: string,
    shape: [#round],
    size: [#large | #small],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Menu = {
  module Root = {
    type props = {children: React.element}
    @module("#/components/Menu") external make: React.component<props> = "Root"
  }

  module Trigger = {
    type props = {label: string, children: DmEmojiUi.triggerChild => React.element}
    @module("#/components/Menu") external make: React.component<props> = "Trigger"
  }

  module Item = {
    type props<'result> = {label: string, onPress: unit => 'result, children: React.element}
    @module("#/components/Menu") external make: React.component<props<'result>> = "Item"
  }

  module ItemIcon = {
    type props = {icon: TEMPLATE.icon, position: [#right]}
    @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
  }
}

@module("./chrome/CircleChromeButton")
external rawChrome: React.component<dict<unknown>> = "CircleChromeButton"

module Container = {
  type props = {children: React.element, handleBackgroundPress: unit => bool}

  let \"LightboxContainer" = React.component(({children, handleBackgroundPress}: props) => {
    let l = Lingui.useLingui().translate
    RadixFocus.useFocusGuards()
    <NativePressable.LightboxBackground
      accessibilityHint=None
      accessibilityLabel={l(Lingui.msg({message: "Close image viewer"}))}
      onPress=handleBackgroundPress
      style={Style.Array([RescriptUi.fixed, RescriptUi.inset0, RescriptUi.z10])}
    >
      <Backdrop />
      <RadixFocus.RemoveScrollBar />
      <RadixFocus.Scope loop=true trapped=true asChild=true>
        <div
          role="dialog"
          ariaModal=true
          ariaLabel={l(Lingui.msg({message: "Image viewer"}))}
          style={{position: "absolute", inset: "0"}}
        >
          {children}
        </div>
      </RadixFocus.Scope>
    </NativePressable.LightboxBackground>
  })

  let make = \"LightboxContainer"
}

module GalleryItem = {
  type props = {
    source: string,
    alt: option<string>,
    @as("type") type_: [#image | #"circle-avi" | #"rect-avi"],
    onLoad: unit => unit,
    hasAnyLoaded: bool,
  }

  let \"LightboxGalleryItem" = React.component((
    {source, alt, type_, onLoad, hasAnyLoaded}: props,
  ) => {
    let {reduceMotionEnabled} = RescriptUi.useA11y()
    let (hasLoaded, setHasLoaded) = ReactState.useBoolState(false)
    let (isFirstToLoad, _) = ReactState.useBoolState(!hasAnyLoaded)
    // Only the first loaded image animates; the delayed loader avoids flicker.
    let zoomInWhenReady = if !reduceMotionEnabled && isFirstToLoad {
      hasAnyLoaded
        ? Style.Array([
            RescriptUi.zoomFadeIn,
            Style.Object(dict{"animationDuration": JsValue.toUnknown("0.5s")}),
          ])
        : Style.Object(dict{"opacity": JsValue.toUnknown(0)})
    } else {
      Style.False
    }
    let handleLoad = () => {
      setHasLoaded(true)
      onLoad()
    }
    let image = switch (type_ :> string) {
    | "circle-avi" | "rect-avi" =>
      <img
        src=source
        style={RescriptUi.flattenCss([
          styles.avi,
          Style.Object(
            dict{"borderRadius": JsValue.toUnknown(type_ === #"circle-avi" ? "50%" : "10%")},
          ),
          zoomInWhenReady,
        ])}
        alt=?alt
        onLoad={_ => handleLoad()}
      />
    | "image" =>
      <ExpoImage.LightboxImage
        source={{uri: source}}
        alt
        style={Style.Array([RescriptUi.wFull, RescriptUi.hFull, zoomInWhenReady])}
        onLoad=handleLoad
        contentFit=#contain
        accessibilityIgnoresInvertColors=true
      />
    | _ => React.null
    }
    <>
      {image}
      {hasLoaded
        ? ReactElements.falseNode
        : <NativeView.Styled
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.justifyCenter,
              RescriptUi.alignCenter,
              RescriptUi.fadeIn,
              Style.Object(
                dict{
                  "opacity": JsValue.toUnknown(0),
                  "animationDuration": JsValue.toUnknown("500ms"),
                  "animationDelay": JsValue.toUnknown("1s"),
                  "animationFillMode": JsValue.toUnknown("both"),
                },
              ),
            ])}
          >
            <Loader size=#xl />
          </NativeView.Styled>}
    </>
  })

  let make = \"LightboxGalleryItem"
}

module Gallery = {
  type props = {
    imgs: array<LightboxTypes.imageSource>,
    initialIndex: option<int>,
    onIndexChange: option<int => unit>,
    onClose: unit => bool,
  }

  let \"LightboxGallery" = React.component((
    {imgs, initialIndex, onIndexChange, onClose}: props,
  ) => {
    let t = RescriptUi.useTheme()
    let l = Lingui.useLingui().translate
    let {reduceMotionEnabled} = RescriptUi.useA11y()
    let (index, setIndex) = ReactState.useIntState(initialIndex->Option.getOr(0))
    let (hasAnyLoaded, setAnyHasLoaded) = ReactState.useBoolState(false)
    let (isAltExpanded, setAltExpanded) = ReactState.useBoolState(false)
    let {gtPhone} = RescriptUi.useBreakpoints()
    let canGoLeft = index >= 1
    let canGoRight = index < imgs->Array.length - 1
    let onPressLeft = React.useCallback3(() => {
      if canGoLeft {
        setIndex(index - 1)
        onIndexChange->Option.forEach(f => f(index - 1))
      }
    }, (index, canGoLeft, onIndexChange))
    let onPressRight = React.useCallback3(() => {
      if canGoRight {
        setIndex(index + 1)
        onIndexChange->Option.forEach(f => f(index + 1))
      }
    }, (index, canGoRight, onIndexChange))
    let onKeyDown = React.useCallback3((event: Browser.keyboardEvent) => {
      switch event.key {
      | "Escape" =>
        event->Browser.preventKeyDefault
        onClose()->ignore
      | "ArrowLeft" => onPressLeft()
      | "ArrowRight" => onPressRight()
      | _ => ()
      }
    }, (onClose, onPressLeft, onPressRight))
    React.useEffect1(() => {
      Browser.addWindowKeydown(onKeyDown)
      Some(() => Browser.removeWindowKeydown(onKeyDown))
    }, [onKeyDown])
    // Leave an orphaned entry if another navigation pushed over our own entry.
    let closedByPopStateRef = React.useRef(false)
    React.useEffect1(() => {
      Browser.pushHistoryEntry({lightbox: true}, "")
      let handlePopState = () => {
        closedByPopStateRef.current = true
        onClose()->ignore
      }
      Browser.addPopState(handlePopState)
      Some(
        () => {
          Browser.removePopState(handlePopState)
          if (
            !closedByPopStateRef.current &&
            Browser.historyState
            ->Nullable.toOption
            ->Option.mapOr(false, state => state.lightbox->Option.getOr(false))
          ) {
            Browser.historyBack()
          }
        },
      )
    }, [onClose])
    let delayedFadeInAnim = reduceMotionEnabled
      ? Style.False
      : Style.Array([
          RescriptUi.fadeIn,
          Style.Object(
            dict{
              "animationDelay": JsValue.toUnknown("0.2s"),
              "animationFillMode": JsValue.toUnknown("both"),
            },
          ),
        ])
    let img = imgs->Array.getUnsafe(index)
    let shareImage = async _ => {
      let url = img.uri
      if (
        typeof(Sharing.navigator) !== #undefined &&
        JsObject.hasProperty(Sharing.navigator, "share") &&
        JsValue.isTruthy(Sharing.shareValue(Sharing.navigator))
      ) {
        try {
          (await Sharing.share(Sharing.navigator, {url: url}))->ignore
        } catch {
        | _ => ()
        }
      } else if (
        typeof(Sharing.navigator) !== #undefined &&
          JsValue.isTruthy(Sharing.clipboard(Sharing.navigator))
      ) {
        try {
          (await Sharing.writeText(Sharing.clipboard(Sharing.navigator), url))->ignore
          RescriptUi.Toast.showDefault(
            React.string(l(Lingui.msg({message: "Link copied to clipboard"}))),
          )->ignore
        } catch {
        | _ =>
          RescriptUi.Toast.show(
            React.string(l(Lingui.msg({message: "Failed to copy link"}))),
            {kind: #error},
          )->ignore
        }
      }
    }
    <NativeView.Styled style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}>
      <NativeView.Styled
        style={Style.Array([RescriptUi.flex1, RescriptUi.justifyCenter, RescriptUi.alignCenter])}
      >
        <GalleryItem
          key={Int.toString(index)}
          source=img.uri
          alt=img.alt
          type_=img.type_
          hasAnyLoaded
          onLoad={() => setAnyHasLoaded(true)}
        />
        {canGoLeft
          ? <NavButton
              onPress=onPressLeft
              style={Style.Array([
                RescriptUi.absolute,
                styles.leftBtn,
                styles.blurredBackdrop,
                RescriptUi.transitionColor,
                delayedFadeInAnim,
              ])}
              hoverStyle=styles.blurredBackdropHover
              color=#secondary
              label={l(Lingui.msg({message: "Previous image"}))}
              shape=#round
              size={gtPhone ? #large : #small}
            >
              {React.jsx(
                SvgIconChevron.\"ChevronLeft_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown(gtPhone ? "md" : "sm"),
                  "style": JsValue.toUnknown({"color": RescriptUi.white(t.palette)}),
                },
              )}
            </NavButton>
          : ReactElements.falseNode}
        {canGoRight
          ? <NavButton
              onPress=onPressRight
              style={Style.Array([
                RescriptUi.absolute,
                styles.rightBtn,
                styles.blurredBackdrop,
                RescriptUi.transitionColor,
                delayedFadeInAnim,
              ])}
              hoverStyle=styles.blurredBackdropHover
              color=#secondary
              label={l(Lingui.msg({message: "Next image"}))}
              shape=#round
              size={gtPhone ? #large : #small}
            >
              {React.jsx(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown(gtPhone ? "md" : "sm"),
                  "style": JsValue.toUnknown({"color": RescriptUi.white(t.palette)}),
                },
              )}
            </NavButton>
          : ReactElements.falseNode}
      </NativeView.Styled>
      {switch img.alt {
      | Some(alt) if JsValue.isTruthy(alt) =>
        <NativeView.ExpandableScroll
          style={Style.Array([
            styles.altScroll,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)"),
                "backdropFilter": JsValue.toUnknown("blur(16px)"),
              },
            ),
            delayedFadeInAnim,
          ])}
          scrollEnabled=isAltExpanded
          contentContainerStyle={Style.Array([RescriptUi.px4xl, RescriptUi.py2xl])}
        >
          <NativePressable.LabelAction
            accessibilityLabel={l(Lingui.msg({message: "Expand alt text"}))}
            accessibilityHint={l(
              Lingui.msg({message: "If alt text is long, toggles alt text expanded state"}),
            )}
            onPress={() => setAltExpanded(!isAltExpanded)}
          >
            <RescriptUi.EllipsizedText
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.leadingSnug,
                Style.Object(dict{"color": JsValue.toUnknown("#fff")}),
              ])}
              numberOfLines={isAltExpanded ? 0. : 3.}
              ellipsizeMode=#tail
            >
              {React.string(alt)}
            </RescriptUi.EllipsizedText>
          </NativePressable.LabelAction>
        </NativeView.ExpandableScroll>
      | _ => React.null
      }}
      {imgs->Array.length > 1
        ? <div ariaLive=#polite ariaAtomic=true style=RescriptUi.srOnlyCss>
            <RescriptUi.Text>
              {React.string(
                l(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Image ${Lingui.Number(
                      Int.toFloat(index) + 1.,
                    )} of ${Lingui.Number(Int.toFloat(imgs->Array.length))}`,
                  }),
                ),
              )}
            </RescriptUi.Text>
          </div>
        : ReactElements.falseNode}
      <Menu.Root>
        <Menu.Trigger label={l(Lingui.msg({message: "Image options"}))}>
          {({props}) =>
            <NativeView.Styled
              style={Style.Array([RescriptUi.absolute, styles.menuBtn, delayedFadeInAnim])}
            >
              {React.jsx(
                rawChrome,
                dict{
                  ...props,
                  "accessible": JsValue.toUnknown(false),
                  "icon": JsValue.toUnknown(SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"),
                  "iconStyle": JsValue.toUnknown({"transform": [{"rotate": "90deg"}]}),
                  "label": JsValue.toUnknown(l(Lingui.msg({message: "Image options"}))),
                },
              )}
            </NativeView.Styled>}
        </Menu.Trigger>
        <ConvoUi.Outer>
          <ConvoUi.Group>
            <Menu.Item label={l(Lingui.msg({message: "Share image"}))} onPress=shareImage>
              <ConvoUi.ItemText>
                {Lingui.trans(Lingui.msg({message: "Share image"}))}
              </ConvoUi.ItemText>
              <Menu.ItemIcon
                icon=SvgIconArrowOutOfBox.\"ArrowOutOfBox_Stroke2_Corner0_Rounded" position=#right
              />
            </Menu.Item>
            <Menu.Item
              label={l(Lingui.msg({message: "Download image"}))}
              onPress={() =>
                Manip.saveImageToMediaLibrary({"uri": img.uri})
                ->JsPromise.catchRaw(_ =>
                  RescriptUi.Toast.show(
                    React.string(l(Lingui.msg({message: "Failed to save image"}))),
                    {kind: #error},
                  )
                )
                ->ignore}
            >
              <ConvoUi.ItemText>
                {Lingui.trans(Lingui.msg({message: "Download image"}))}
              </ConvoUi.ItemText>
              <Menu.ItemIcon
                icon=SvgIconDownload.\"Download_Stroke2_Corner0_Rounded" position=#right
              />
            </Menu.Item>
          </ConvoUi.Group>
        </ConvoUi.Outer>
      </Menu.Root>
      <NativeView.Styled
        style={Style.Array([RescriptUi.absolute, styles.closeBtn, delayedFadeInAnim])}
      >
        <CircleChromeButton
          icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"
          label={l(Lingui.msg({message: "Close image viewer"}))}
          onPress=onClose
        />
      </NativeView.Styled>
      {imgs->Array.length > 1
        ? <NativeView
            pointerEvents=#none
            style={Style.Array([RescriptUi.absolute, styles.pagerDots, delayedFadeInAnim])}
          >
            <PagerDots count={Int.toFloat(imgs->Array.length)} activeIndex={Int.toFloat(index)} />
          </NativeView>
        : ReactElements.falseNode}
    </NativeView.Styled>
  })

  let make = \"LightboxGallery"
}

let \"Lightbox" = React.component((_props: props) => {
  let {activeLightbox} = LightboxState.useLightbox()
  let {closeLightbox} = LightboxState.useLightboxControls()
  switch activeLightbox {
  | Null.Value(lightbox) =>
    <RescriptUi.ThemeProvider theme=#dark>
      <Container handleBackgroundPress=closeLightbox>
        <Gallery
          key=lightbox.id
          imgs=lightbox.images
          initialIndex={Some(lightbox.index)}
          onIndexChange=lightbox.onIndexChange
          onClose=closeLightbox
        />
      </Container>
    </RescriptUi.ThemeProvider>
  | Null => React.null
  }
})

let make = \"Lightbox"
