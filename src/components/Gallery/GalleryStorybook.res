module Style = NativeStyle
module Ui = RescriptUi

// Local fixtures resolved through Expo Asset on every platform.
@module("../../../assets/kawaii.png") external kawaiiAsset: ExpoAsset.asset = "default"
@module("../../../assets/kawaii_smol.png") external kawaiiSmolAsset: ExpoAsset.asset = "default"

@module("../../../assets/images/welcome-modal-bg.jpg")
external welcomeAsset: ExpoAsset.asset = "default"

let kawaii = ExpoAsset.fromModule(kawaiiAsset).uri
let kawaiiSmol = ExpoAsset.fromModule(kawaiiSmolAsset).uri
let welcome = ExpoAsset.fromModule(welcomeAsset).uri

let dimensions = (width, height) => Style.Object(
  dict{"width": JsValue.toUnknown(width), "height": JsValue.toUnknown(height)},
)

let widthStyle = width => Style.Object(dict{"width": JsValue.toUnknown(width)})
let controlsStyle = Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])
let node = ReactElements.RenderChild.node

module Section = {
  @react.component
  let make = (~titleText, ~descriptionText=?, ~testID, ~children) =>
    <NativeView style={Style.Array([Ui.gapMd])} testID>
      <Ui.Heading3>{titleText}</Ui.Heading3>
      {switch descriptionText {
      | Some(description) =>
        <Typography.TextView style={Style.Array([Ui.leadingSnug])}>
          {description}
        </Typography.TextView>
      | None => React.null
      }}
      {children}
    </NativeView>
}

module Caption = {
  @react.component
  let make = (~children) => {
    let theme = Ui.useTheme()
    <Typography.TextView
      style={Style.Array([Ui.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
    >
      {children}
    </Typography.TextView>
  }
}

module Card = {
  @react.component
  let make = (~width, ~height, ~title, ~tone=#primary) => {
    let theme = Ui.useTheme()
    let backgroundColor = switch tone {
    | #primary => theme.palette.primary_100
    | #positive => theme.palette.positive_100
    | #negative => theme.palette.negative_100
    }
    <NativeView
      style={Style.Array([
        Ui.roundedMd,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.pSm,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(width),
            "height": JsValue.toUnknown(height),
            "backgroundColor": JsValue.toUnknown(backgroundColor),
          },
        ),
      ])}
    >
      <Typography.TextView style={Style.Array([Ui.fontBold, Ui.textCenter])}>
        {React.string(title)}
      </Typography.TextView>
      <Typography.TextView style={Style.Array([Ui.textXs, Ui.textCenter])}>
        {React.float(Math.round(width))}
        {React.string("×")}
        {React.float(height)}
      </Typography.TextView>
    </NativeView>
  }
}

module ImageFrame = {
  @react.component
  let make = (~uri, ~width, ~height) => {
    let theme = Ui.useTheme()
    <ExpoImage.Uri
      source={{uri: uri}}
      contentFit=#cover
      accessibilityIgnoresInvertColors=true
      accessibilityLabel=""
      accessibilityHint=""
      style={Style.Array([
        Ui.roundedMd,
        Style.Object(theme.atoms.bg_contrast_25),
        dimensions(width, height),
      ])}
    />
  }
}

module PageDotsExample = {
  @react.component
  let make = () => {
    let ref = React.useRef(Nullable.null)
    let ids = [1, 2, 3, 4, 5]
    let (snapToItems, setSnapToItems) = React.useState(() => false)
    <Section
      titleText={React.string("Optional page dots")}
      descriptionText={React.string(
        "One dot per item, even when several cards fit. On web, click a dot to left-align its card, stopping at the end of the gallery. Highlighting follows the scroll position, so an earlier dot may stay highlighted. Dots are read-only on native.",
      )}
      testID="galleryStorybook-dots"
    >
      <NativeView style=controlsStyle>
        <Button
          label="Reveal last card"
          testID="galleryStorybook-dots-reveal"
          color=#secondary
          size=#small
          onPress={_ =>
            ref.current
            ->Nullable.toOption
            ->Option.forEach(handle =>
              handle.GenericGallery.scrollIntoView(Int.toFloat(ids->Array.length - 1))
            )}
        >
          <Button.Text>{React.string("Reveal last card")}</Button.Text>
        </Button>
        <Button
          label="Toggle native snapping"
          testID="galleryStorybook-dots-snap"
          color=#secondary
          size=#small
          onPress={_ => setSnapToItems(value => !value)}
        >
          <Button.Text>
            {React.string(snapToItems ? "Native snapping: on" : "Native snapping: off")}
          </Button.Text>
        </Button>
      </NativeView>
      <GenericGallery.RootView
        ref={ReactRef.Object(ref)}
        snapToItems
        label="Page dot example"
        testID="galleryStorybook-dots-root"
        footer={<PageDots testID="galleryStorybook-dots-pagination" />}
      >
        {ids
        ->Array.map(id => {
          let label = `Card ${Int.toString(id)}`
          <GenericGallery.ItemView
            key={Int.toString(id)}
            label
            testID={`galleryStorybook-dots-card-${Int.toString(id)}`}
            children={node(<Card width=240. height=120. title=label />)}
          />
        })
        ->React.array}
      </GenericGallery.RootView>
    </Section>
  }
}

module ImageContent = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    <Section
      testID="galleryStorybook-images"
      titleText={Lingui.trans(Lingui.msg({message: "Image content"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "Portrait, square, and landscape frames as plain children. The frames, not the gallery, decide the sizes.",
        }),
      )}
    >
      <GenericGallery.RootView
        label={translate(Lingui.msg({message: "Image frames in different shapes"}))}
        testID="galleryStorybook-images-root"
      >
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Portrait frame"}))}
          children={node(<ImageFrame uri=welcome width=120. height=160. />)}
        />
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Square frame"}))}
          children={node(<ImageFrame uri=kawaii width=140. height=140. />)}
        />
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Landscape frame"}))}
          children={node(<ImageFrame uri=kawaiiSmol width=220. height=124. />)}
        />
      </GenericGallery.RootView>
      <Caption>{React.string("120×160, 140×140, 220×124")}</Caption>
    </Section>
  }
}

module ImageAdapter = {
  @react.component
  let make = () => {
    let {openLightbox} = LightboxState.useLightboxControls()
    let {translate} = Lingui.useLingui()
    let adapterImages: array<Post.viewImage> = [
      {
        thumb: kawaii,
        fullsize: kawaii,
        alt: translate(Lingui.msg({message: "A kawaii scene"})),
        aspectRatio: Nullable.make({Post.width: 1920., height: 1080.}),
      },
      {
        thumb: welcome,
        fullsize: welcome,
        alt: "",
        aspectRatio: Nullable.make({Post.width: 1432., height: 1025.}),
      },
      {
        thumb: kawaiiSmol,
        fullsize: kawaiiSmol,
        alt: translate(Lingui.msg({message: "A small kawaii scene with no ratio on record"})),
        aspectRatio: Nullable.undefined,
      },
      {
        thumb: welcome,
        fullsize: welcome,
        alt: "",
        aspectRatio: Nullable.make({Post.width: 1., height: 3.}),
      },
    ]
    let onPress = (index, refs, fetchedDims, onIndexChange) =>
      openLightbox({
        images: adapterImages->Array.mapWithIndex((image, i) => {
          LightboxTypes.uri: image.fullsize,
          thumbUri: image.thumb,
          alt: Some(image.alt),
          dimensions: switch image.aspectRatio {
          | Nullable.Value(ratio) => Null.make(ratio :> MediaUtil.dimensions)
          | _ => Null.null
          },
          thumbRect: Null.null,
          thumbRef: switch refs->Array.get(i)->Option.flatMap(Nullable.toOption) {
          | Some(ref) => Nullable.make(ref)
          | None => Nullable.null
          },
          thumbDimensions: fetchedDims->Array.get(i)->Option.getOr(Null.null),
          thumbBorderRadius: Some(8.),
          type_: #image,
        }),
        index,
        metricsContext: None,
        onIndexChange,
      })
    <Section
      testID="galleryStorybook-adapter"
      titleText={Lingui.trans(Lingui.msg({message: "Production image adapter"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "The carousel used for post images. Tap an image to open the lightbox, change images, and close it: it should land on the right thumbnail. The first and last images are cropped, and the third learns its size when it loads.",
        }),
      )}
    >
      <ImageGallery
        images=adapterImages onPress viewContext=None isWithinQuote=None metricsPostContext=None
      />
    </Section>
  }
}

module MixedContent = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let (width, setWidth) = ReactState.useFloatState(0.)
    let wideWidth = (width === 0. ? 300. : width) + 80.
    let wideCardSize = Math.round(wideWidth)
    let galleryWidth = Math.round(width)
    <Section
      testID="galleryStorybook-mixed"
      titleText={Lingui.trans(Lingui.msg({message: "Mixed content and sizes"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "Cards of different widths and heights, an image, and a card wider than the gallery. The strip is as tall as the tallest card, and nothing is cropped or resized.",
        }),
      )}
    >
      <NativeView.Layout onLayout={event => setWidth(event.nativeEvent["layout"].width)}>
        <GenericGallery.RootView
          label={translate(Lingui.msg({message: "Cards and images of different sizes"}))}
          testID="galleryStorybook-mixed-root"
        >
          <GenericGallery.ItemView
            label={translate(Lingui.msg({message: "Small card"}))}
            testID="galleryStorybook-mixed-small"
            children={node(
              <Card width=100. height=80. title={translate(Lingui.msg({message: "Small"}))} />,
            )}
          />
          <GenericGallery.ItemView
            label={translate(Lingui.msg({message: "Medium card"}))}
            children={node(
              <Card
                width=220.
                height=160.
                title={translate(Lingui.msg({message: "Medium"}))}
                tone=#positive
              />,
            )}
          />
          <GenericGallery.ItemView
            label={translate(Lingui.msg({message: "Tall card"}))}
            testID="galleryStorybook-mixed-tall"
            children={node(
              <Card
                width=140.
                height=240.
                title={translate(Lingui.msg({message: "Tall"}))}
                tone=#negative
              />,
            )}
          />
          <GenericGallery.ItemView
            label={translate(Lingui.msg({message: "Image"}))}
            children={node(<ImageFrame uri=kawaii width=180. height=120. />)}
          />
          <GenericGallery.ItemView
            label={translate(Lingui.msg({message: "Wide card"}))}
            testID="galleryStorybook-mixed-wide"
            children={node(
              <Card width=wideWidth height=100. title={translate(Lingui.msg({message: "Wide"}))} />,
            )}
          />
        </GenericGallery.RootView>
      </NativeView.Layout>
      <Caption>
        {Lingui.trans(
          Lingui.msg({
            message: Lingui.macroTemplate`Sizes: 100×80, 220×160, 140×240, 180×120, and a wide card of ${Lingui.Number(
              wideCardSize,
            )}×100, which is the gallery width of ${Lingui.Number(galleryWidth)} plus 80.`,
          }),
        )}
      </Caption>
    </Section>
  }
}

module StretchingContent = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let (expanded, setExpanded) = React.useState(() => true)
    let (showTallest, setShowTallest) = React.useState(() => true)
    <Section
      testID="galleryStorybook-stretch"
      titleText={Lingui.trans(Lingui.msg({message: "Stretching cards"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "Cards stretch to the tallest sibling. Shortening or removing the tall card should let the whole row shrink again.",
        }),
      )}
    >
      <NativeView style=controlsStyle>
        <Button
          label={translate(Lingui.msg({message: "Toggle tall content"}))}
          testID="galleryStorybook-stretch-resize"
          color=#secondary
          size=#small
          onPress={_ => setExpanded(value => !value)}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Toggle tall content"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Toggle tallest card"}))}
          testID="galleryStorybook-stretch-remove"
          color=#secondary
          size=#small
          onPress={_ => setShowTallest(value => !value)}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Toggle tallest card"}))}</Button.Text>
        </Button>
      </NativeView>
      <GenericGallery.RootView
        stretch=true
        label={translate(Lingui.msg({message: "Equal-height cards"}))}
        testID="galleryStorybook-stretch-root"
      >
        {(showTallest ? [0, 1, 2] : [0, 1])
        ->Array.map(index =>
          <GenericGallery.ItemView
            key={Int.toString(index)}
            testID={`galleryStorybook-stretch-${Int.toString(index)}`}
            children={node(
              <NativeView
                testID={`galleryStorybook-stretch-card-${Int.toString(index)}`}
                style={Style.Array([
                  Ui.flexGrow,
                  Ui.gapSm,
                  Ui.pMd,
                  Ui.roundedMd,
                  Style.Object(theme.atoms.bg_contrast_25),
                  widthStyle(160.),
                ])}
              >
                <Typography.TextView style={Style.Array([Ui.fontBold])}>
                  {Lingui.trans(
                    Lingui.msg({
                      message: Lingui.macroTemplate`Card ${Lingui.Number(Int.toFloat(index))}`,
                    }),
                  )}
                </Typography.TextView>
                {if index === 1 {
                  <Typography.TextView>
                    {Lingui.trans(
                      Lingui.msg({message: "A little more content than the first card."}),
                    )}
                  </Typography.TextView>
                } else if index === 2 && expanded {
                  <Typography.TextView>
                    {Lingui.trans(
                      Lingui.msg({
                        message: "This card has enough text to wrap over many lines. Its siblings should stretch to match its height without stretching any images or imposing a fixed height. When this text disappears, all of the cards should shrink again.",
                      }),
                    )}
                  </Typography.TextView>
                } else {
                  React.null
                }}
              </NativeView>,
            )}
          />
        )
        ->React.array}
      </GenericGallery.RootView>
    </Section>
  }
}

// Retain the original named ICU placeholder when the compiler inlines a state tuple read.
let tappedLabel = count =>
  Lingui.trans(
    Lingui.msg({message: Lingui.macroTemplate`Tapped ${Lingui.Number(Int.toFloat(count))} times`}),
  )

module InteractiveChildren = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let (count, setCount) = React.useState(() => 0)
    let (text, setText) = ReactState.useStringState("")
    let (focusCount, setFocusCount) = React.useState(() => 0)
    let (pressCount, setPressCount) = React.useState(() => 0)
    let (focused, setFocused) = ReactState.useBoolState(false)
    <Section
      testID="galleryStorybook-interactive"
      titleText={Lingui.trans(Lingui.msg({message: "Interactive children"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "Buttons and text fields work without starting a drag. Type, select text with the arrow keys, and click. The last item uses the focus render function to make its own button the keyboard target, which Enter and Space should press.",
        }),
      )}
    >
      <GenericGallery.RootView
        label={translate(Lingui.msg({message: "Interactive items"}))}
        testID="galleryStorybook-interactive-root"
      >
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Counter"}))}
          children={node(
            <NativeView style={Style.Array([Ui.gapSm, Ui.alignStart, widthStyle(180.)])}>
              <Button
                label={translate(Lingui.msg({message: "Increment counter"}))}
                color=#primary
                size=#large
                testID="galleryStorybook-interactive-counter"
                onPress={_ => setCount(c => c + 1)}
              >
                <Button.Text>{tappedLabel(count)}</Button.Text>
              </Button>
            </NativeView>,
          )}
        />
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Text field"}))}
          children={node(
            <NativeView style={Style.Array([widthStyle(240.)])}>
              <TextField.RootComponent>
                <TextField.InputView
                  label={translate(Lingui.msg({message: "Gallery text field"}))}
                  value=text
                  onChangeText=setText
                  testID="galleryStorybook-interactive-input"
                />
              </TextField.RootComponent>
            </NativeView>,
          )}
        />
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Focus target"}))}
          children={ReactElements.RenderChild.renderer(({
            GenericGallery.focusRef: focusRef,
            tabIndex,
            onFocus,
          }) =>
            <NativePressable.FocusableTarget
              ref=focusRef
              tabIndex
              accessibilityRole=#button
              accessibilityLabel={translate(Lingui.msg({message: "Focus target"}))}
              accessibilityHint={translate(
                Lingui.msg({message: "Counts how many times it was focused and pressed"}),
              )}
              testID="galleryStorybook-interactive-focus"
              onPress={() => setPressCount(c => c + 1)}
              onFocus={() => {
                onFocus()
                setFocused(true)
                setFocusCount(c => c + 1)
              }}
              onBlur={() => setFocused(false)}
              style={Style.Array([
                Ui.roundedMd,
                Ui.alignCenter,
                Ui.justifyCenter,
                Ui.border,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  focused ? theme.atoms.border_contrast_high : theme.atoms.border_contrast_low,
                ),
                dimensions(180., 100.),
              ])}
            >
              <Typography.TextView style={Style.Array([Ui.fontBold])}>
                {Lingui.trans(Lingui.msg({message: "Focus target"}))}
              </Typography.TextView>
              <Typography.TextView
                style={Style.Array([Ui.textXs])} testID="galleryStorybook-interactive-focus-count"
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Focused ${Lingui.Number(
                      Int.toFloat(focusCount),
                    )} times`,
                  }),
                )}
              </Typography.TextView>
              <Typography.TextView
                style={Style.Array([Ui.textXs])} testID="galleryStorybook-interactive-press-count"
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Pressed ${Lingui.Number(
                      Int.toFloat(pressCount),
                    )} times`,
                  }),
                )}
              </Typography.TextView>
            </NativePressable.FocusableTarget>
          )}
        />
      </GenericGallery.RootView>
      <Caption>
        {Lingui.trans(
          Lingui.msg({message: Lingui.macroTemplate`Text: “${Lingui.Text(text)}”`}),
        )}
      </Caption>
    </Section>
  }
}

type dynamicCard = {id: int, tall: bool, wide: bool}
type navigation = {index: float, previous: float, events: int}

module ChangingContent = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let ref = React.useRef(Nullable.null)
    let nextId = React.useRef(4)
    let (cards, setCards) = React.useState(() => [
      {id: 1, tall: false, wide: false},
      {id: 2, tall: false, wide: false},
      {id: 3, tall: false, wide: false},
    ])
    let (showIntro, setShowIntro) = React.useState(() => true)
    let (nav, setNav) = React.useState(() => {index: 0., previous: 0., events: 0})
    let toggleFirst = field =>
      setCards(prev =>
        prev->Array.mapWithIndex((card, i) =>
          if i === 0 {
            switch field {
            | #tall => {...card, tall: !card.tall}
            | #wide => {...card, wide: !card.wide}
            }
          } else {
            card
          }
        )
      )
    let cardLabel = card =>
      translate(
        Lingui.msg({message: Lingui.macroTemplate`Card ${Lingui.Number(Int.toFloat(card.id))}`}),
      )
    <Section
      testID="galleryStorybook-changing"
      titleText={Lingui.trans(Lingui.msg({message: "Changing content"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "Change the items from outside. Resizing, reordering, and revealing are not user navigation, so the event count should only go up when you swipe, drag, or use the arrow keys.",
        }),
      )}
    >
      <NativeView style=controlsStyle>
        <Button
          label={translate(Lingui.msg({message: "Add card"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-add"
          onPress={_ => {
            // Allocate outside the updater, which StrictMode replays.
            let id = nextId.current
            nextId.current = id + 1
            setCards(prev => Array.concat(prev, [{id, tall: false, wide: false}]))
          }}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Add"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Remove last card"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-remove-last"
          onPress={_ => setCards(prev => prev->Array.slice(~start=0, ~end=-1))}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Remove last"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Remove first card"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-remove-first"
          onPress={_ => setCards(prev => prev->Array.slice(~start=1))}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Remove first"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Reverse the order"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-reverse"
          onPress={_ =>
            setCards(prev => {
              let next = Array.copy(prev)
              Array.reverse(next)
              next
            })}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Reverse"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Make the first card taller or shorter"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-tall"
          onPress={_ => toggleFirst(#tall)}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Tall / short"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Make the first card wider or narrower"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-wide"
          onPress={_ => toggleFirst(#wide)}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Wide / narrow"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Show or hide the intro card"}))}
          color=#secondary
          size=#small
          testID="galleryStorybook-changing-intro"
          onPress={_ => setShowIntro(v => !v)}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Toggle intro"}))}</Button.Text>
        </Button>
        <Button
          label={translate(Lingui.msg({message: "Reveal the last card"}))}
          color=#primary
          size=#small
          testID="galleryStorybook-changing-reveal"
          onPress={_ =>
            ref.current
            ->Nullable.toOption
            ->Option.forEach(handle =>
              handle.GenericGallery.scrollIntoView(
                Int.toFloat((showIntro ? 1 : 0) + cards->Array.length),
              )
            )}
        >
          <Button.Text>{Lingui.trans(Lingui.msg({message: "Reveal last"}))}</Button.Text>
        </Button>
      </NativeView>
      <GenericGallery.RootView
        ref={ReactRef.Object(ref)}
        label={translate(Lingui.msg({message: "Cards that change"}))}
        testID="galleryStorybook-changing-root"
        onIndexChange={(index, previous) =>
          setNav(prev => {index, previous, events: prev.events + 1})}
      >
        {showIntro
          ? <GenericGallery.ItemView
              key="intro"
              label={translate(Lingui.msg({message: "Intro card"}))}
              children={node(
                <Card
                  width=120.
                  height=100.
                  title={translate(Lingui.msg({message: "Intro"}))}
                  tone=#positive
                />,
              )}
            />
          : React.null}
        <>
          {cards
          ->Array.map(card =>
            <GenericGallery.ItemView
              key={Int.toString(card.id)}
              label={cardLabel(card)}
              testID={`galleryStorybook-changing-card-${Int.toString(card.id)}`}
              children={node(
                <Card
                  width={card.wide ? 260. : 130.}
                  height={card.tall ? 200. : 100.}
                  title={cardLabel(card)}
                />,
              )}
            />
          )
          ->React.array}
        </>
        {[
          <GenericGallery.ItemView
            key="end"
            label={translate(Lingui.msg({message: "End card"}))}
            children={node(
              <Card
                width=120.
                height=100.
                title={translate(Lingui.msg({message: "End"}))}
                tone=#negative
              />,
            )}
          />,
        ]->React.array}
      </GenericGallery.RootView>
      <Typography.TextView testID="galleryStorybook-changing-nav">
        {Lingui.trans(
          Lingui.msg({
            message: Lingui.macroTemplate`Active index ${Lingui.Number(
              nav.index,
            )} (from ${Lingui.Number(nav.previous)}), ${Lingui.Number(
              Int.toFloat(nav.events),
            )} user navigation events`,
          }),
        )}
      </Typography.TextView>
    </Section>
  }
}

module CardStrip = {
  @react.component
  let make = (~label, ~testID) => {
    let {translate} = Lingui.useLingui()
    <GenericGallery.RootView label testID>
      <GenericGallery.ItemView
        children={node(
          <Card width=120. height=80. title={translate(Lingui.msg({message: "One"}))} />,
        )}
      />
      <GenericGallery.ItemView
        children={node(
          <Card
            width=120. height=80. title={translate(Lingui.msg({message: "Two"}))} tone=#positive
          />,
        )}
      />
      <GenericGallery.ItemView
        children={node(
          <Card
            width=120. height=80. title={translate(Lingui.msg({message: "Three"}))} tone=#negative
          />,
        )}
      />
    </GenericGallery.RootView>
  }
}

module ConstrainedAndBleeding = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    let (narrow, setNarrow) = React.useState(() => true)
    <Section
      testID="galleryStorybook-containers"
      titleText={Lingui.trans(Lingui.msg({message: "Constrained and bleeding containers"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "The gallery fills whatever width it has. Inside a bleed ancestor, the first and last items line up with the padded content while the rest run to the outer edge.",
        }),
      )}
    >
      <Button
        label={narrow
          ? translate(Lingui.msg({message: "Make the panel wide"}))
          : translate(Lingui.msg({message: "Make the panel narrow"}))}
        color=#secondary
        size=#small
        testID="galleryStorybook-containers-toggle"
        onPress={_ => setNarrow(v => !v)}
      >
        <Button.Text>
          {narrow
            ? Lingui.trans(Lingui.msg({message: "Make wide"}))
            : Lingui.trans(Lingui.msg({message: "Make narrow"}))}
        </Button.Text>
      </Button>
      <NativeView
        testID="galleryStorybook-containers-panel"
        style={Style.Array([
          Ui.border,
          Ui.roundedMd,
          Ui.pSm,
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(
            dict{
              "width": narrow ? JsValue.toUnknown(200.) : JsValue.toUnknown("100%"),
              "maxWidth": JsValue.toUnknown("100%"),
            },
          ),
        ])}
      >
        <CardStrip
          label={translate(Lingui.msg({message: "Cards in a constrained panel"}))}
          testID="galleryStorybook-containers-panel-root"
        />
      </NativeView>
      <Bleed>
        <NativeView
          testID="galleryStorybook-containers-bleed"
          style={Style.Array([
            Ui.gapSm,
            Ui.pyMd,
            Style.Object(theme.atoms.bg_contrast_25),
            Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(16.)}),
          ])}
        >
          <Typography.TextView style={Style.Array([Ui.fontBold])}>
            {Lingui.trans(Lingui.msg({message: "Padded container"}))}
          </Typography.TextView>
          <CardStrip
            label={translate(Lingui.msg({message: "Cards that bleed to the container edges"}))}
            testID="galleryStorybook-containers-bleed-root"
          />
        </NativeView>
      </Bleed>
    </Section>
  }
}

module EmptyAndSingle = {
  @react.component
  let make = () => {
    let theme = Ui.useTheme()
    let {translate} = Lingui.useLingui()
    <Section
      testID="galleryStorybook-edge"
      titleText={Lingui.trans(Lingui.msg({message: "Empty and single"}))}
      descriptionText={Lingui.trans(
        Lingui.msg({
          message: "An empty gallery takes up no space. A single item behaves like any other, without dragging or arrow key navigation to go anywhere.",
        }),
      )}
    >
      <NativeView
        style={Style.Array([Ui.borderT, Ui.borderB, Style.Object(theme.atoms.border_contrast_low)])}
      >
        <GenericGallery.RootView
          label={translate(Lingui.msg({message: "Empty gallery"}))}
          testID="galleryStorybook-edge-empty"
        />
      </NativeView>
      <Caption>{Lingui.trans(Lingui.msg({message: "The two lines above should touch."}))}</Caption>
      <GenericGallery.RootView
        label={translate(Lingui.msg({message: "Gallery with one item"}))}
        testID="galleryStorybook-edge-single"
      >
        <GenericGallery.ItemView
          label={translate(Lingui.msg({message: "Only card"}))}
          children={node(
            <Card width=160. height=90. title={translate(Lingui.msg({message: "Only"}))} />,
          )}
        />
      </GenericGallery.RootView>
    </Section>
  }
}

// Examples for manual QA, intentionally kept out of the gallery's index.
@react.component
let make = () =>
  <NativeView style={Style.Array([Ui.gap3xl])} testID="galleryStorybook">
    <Ui.Heading2>{Lingui.trans(Lingui.msg({message: "Gallery"}))}</Ui.Heading2>
    <Typography.TextView style={Style.Array([Ui.leadingSnug])}>
      {Lingui.trans(
        Lingui.msg({
          message: "A horizontal strip of any content. Each item keeps its own width and height, and the strip is as tall as the tallest one.",
        }),
      )}
    </Typography.TextView>
    <PageDotsExample />
    <ImageContent />
    <ImageAdapter />
    <MixedContent />
    <StretchingContent />
    <InteractiveChildren />
    <ChangingContent />
    <ConstrainedAndBleeding />
    <EmptyAndSingle />
  </NativeView>

let \"GalleryStorybook" = make
