module Style = NativeStyle
type value = SdkRichText.value

type props = {
  value: value,
  testID?: string,
  style?: NativeStyle.t,
  numberOfLines?: float,
  disableLinks?: bool,
  selectable?: bool,
  enableTags?: bool,
  authorHandle?: string,
  onLinkPress?: NativeEvents.linkPress,
  interactiveStyle?: NativeStyle.t,
  emojiMultiplier?: float,
  onLayout?: NativeEvents.layoutEvent => unit,
  onTextLayout?: NativeEvents.textLayoutEvent => unit,
  shouldProxyLinks?: bool,
  suffix?: React.element,
  suffixOffset?: float,
  disableMentionFacetValidation?: bool,
}

@get external rawValue: props => SdkRichText.TextInput.t = "value"
@get external rawStyle: props => Style.t = "style"
@get external interactiveStyle: props => Style.t = "interactiveStyle"
@get external testID: props => Nullable.t<string> = "testID"
@get external numberOfLines: props => Nullable.t<float> = "numberOfLines"
@get external disableLinks: props => Nullable.t<bool> = "disableLinks"
@get external selectable: props => Nullable.t<bool> = "selectable"
@get external enableTags: props => Nullable.t<bool> = "enableTags"
@get external authorHandle: props => Nullable.t<string> = "authorHandle"
@get external onLinkPress: props => Nullable.t<NativeEvents.linkPress> = "onLinkPress"
@get external emojiMultiplier: props => Nullable.t<float> = "emojiMultiplier"
@get external onLayout: props => Nullable.t<NativeEvents.layoutEvent => unit> = "onLayout"

@get
external onTextLayout: props => Nullable.t<NativeEvents.textLayoutEvent => unit> = "onTextLayout"

@get external shouldProxyLinks: props => Nullable.t<bool> = "shouldProxyLinks"
@get external suffix: props => React.element = "suffix"
@get external suffixOffset: props => Nullable.t<float> = "suffixOffset"

@get
external disableMentionFacetValidation: props => Nullable.t<bool> = "disableMentionFacetValidation"

let numericDefault = (value, default) =>
  switch value {
  | Nullable.Value(value) => value
  | Null => 0.0
  | Undefined => default
  }

let wordWrap = {"wordWrap": 1}
let nbsp = "\u00A0"
// Lifted from SDK facet detection without the global/multiline flags.
let urlRegex = /(^|\s|\()((https?:\/\/[\S]+)|((?<domain>[a-z][a-z0-9]*(\.[a-z0-9]+)+)[\S]*))/i

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/alf/typography") external isOnlyEmoji: string => bool = "isOnlyEmoji"
type flattened = {fontSize: Nullable.t<float>}
@module("#/alf") external flatten: Style.t => flattened = "flatten"
@module("#/alf") @scope(("atoms", "text_sm")) external defaultFontSize: float = "fontSize"

// Explicit undefined props and static child arrays mirror the original
// renderer's distinct emoji-only and line-limited component call shapes.
type textProps = {
  emoji: bool,
  selectable: Nullable.t<bool>,
  testID: Nullable.t<string>,
  style: Style.t,
  onLayout: Nullable.t<NativeEvents.layoutEvent => unit>,
  onTextLayout: Nullable.t<NativeEvents.textLayoutEvent => unit>,
  dataSet: {"wordWrap": int},
  children: array<React.element>,
}

type limitedTextProps = {
  emoji: bool,
  selectable: Nullable.t<bool>,
  testID: Nullable.t<string>,
  style: Style.t,
  numberOfLines: Nullable.t<float>,
  onLayout: Nullable.t<NativeEvents.layoutEvent => unit>,
  onTextLayout: Nullable.t<NativeEvents.textLayoutEvent => unit>,
  dataSet: {"wordWrap": int},
  children: array<React.element>,
}

@module("#/components/Typography") external emojiText: React.component<textProps> = "Text"
@module("#/components/Typography") external limitedText: React.component<limitedTextProps> = "Text"

type mentionLinkProps = {
  selectable: Nullable.t<bool>,
  to: string,
  style: Style.t,
  dataSet: {"wordWrap": int},
  shouldProxy: Nullable.t<bool>,
  onPress: Nullable.t<NativeEvents.linkPress>,
  children: React.element,
}

type webLinkProps = {
  selectable: Nullable.t<bool>,
  to: string,
  style: Style.t,
  dataSet: {"wordWrap": int},
  shareOnLongPress: bool,
  shouldProxy: Nullable.t<bool>,
  onPress: Nullable.t<NativeEvents.linkPress>,
  emoji: bool,
  children: React.element,
}

@module("#/components/Link")
external mentionLink: React.component<mentionLinkProps> = "InlineLinkText"

@module("#/components/Link") external webLink: React.component<webLinkProps> = "InlineLinkText"

module ProfileHoverCard = {
  type props = {did: string, children: React.element}

  @module("#/components/ProfileHoverCard")
  external make: React.component<props> = "ProfileHoverCard"
}

module RichTextTag = {
  type props = {display: string, tag: string, textStyle: Style.t, authorHandle: Nullable.t<string>}
  @module("#/components/RichTextTag") external make: React.component<props> = "RichTextTag"
}

@module("#/lexicons") @scope(("app", "bsky", "richtext", "facet"))
external tagSchema: LexiconBindings.schema<SdkRichText.tag> = "tag"

// Lowered JSX is otherwise cached as one broad React Compiler expression.
// The original production renderer caches styles, facet children and each
// visible text branch independently; preserve those measured dependencies.
let \"RichText" = React.component(@directive("'use no memo'") (props: props) => {
  let testID = testID(props)
  let value = rawValue(props)
  let style = rawStyle(props)
  let numberOfLines = numberOfLines(props)
  let disableLinks = disableLinks(props)
  let selectable = selectable(props)
  let enableTags = switch enableTags(props) {
  | Nullable.Undefined => Nullable.make(false)
  | value => value
  }
  let authorHandle = authorHandle(props)
  let onLinkPress = onLinkPress(props)
  let interactiveStyle = interactiveStyle(props)
  let emojiMultiplier = numericDefault(emojiMultiplier(props), 1.85)
  let onLayout = onLayout(props)
  let onTextLayout = onTextLayout(props)
  let shouldProxyLinks = shouldProxyLinks(props)
  let suffix = suffix(props)
  let suffixOffset = numericDefault(suffixOffset(props), 0.0)
  let disableMentionFacetValidation = disableMentionFacetValidation(props)
  let richText = React.useMemo1(() =>
    switch value {
    | SdkRichText.TextInput.Instance(rt) => (rt :> SdkRichText.t)
    | TextValue(_) | Other(_) =>
      let rt = SdkRichText.TextInput.make({text: value})
      rt->SdkRichText.detectFacetsWithoutResolution
      rt
    }
  , [value])
  let text = SdkRichText.text(richText)
  let facets = SdkRichText.facetsRaw(richText)
  let rtlStyle = React.useMemo1(
    () =>
      isNative && TextDirection.isRTLText(text)
        ? Style.Object(dict{"textAlign": JsValue.toUnknown("right")})
        : Style.Null,
    [text],
  )
  let plainStyles = React.useMemo2(() => Style.Array([style, rtlStyle]), (style, rtlStyle))
  let suffixStyles = React.useMemo2(() =>
    JsValue.isTruthy(suffix) && JsValue.isTruthy(suffixOffset)
      ? RescriptUi.android(
          Style.Object(
            dict{
              "paddingBottom": JsValue.toUnknown(suffixOffset),
              "marginBottom": JsValue.toUnknown(-suffixOffset),
            },
          ),
        )
      : Style.Null
  , (suffix, suffixOffset))
  let interactiveStyles = React.useMemo2(
    () => Style.Array([plainStyles, interactiveStyle]),
    (plainStyles, interactiveStyle),
  )
  let noFacets = switch facets {
  | Nullable.Value(facets) => !JsValue.isTruthy(JsArray.rawLength(facets))
  | _ => true
  }
  let emojiOnly = noFacets && isOnlyEmoji(text)
  let flattened = React.useMemo2(
    () => emojiOnly ? Nullable.make(flatten(style)) : Nullable.undefined,
    (style, emojiOnly),
  )
  let emojiSize = switch flattened {
  | Nullable.Value(flattened) =>
    Nullable.make(
      switch flattened.fontSize {
      | Nullable.Value(size) => size
      | _ => defaultFontSize
      } *
      emojiMultiplier,
    )
  | _ => Nullable.undefined
  }
  let renderStyle = React.useMemo3(() =>
    switch emojiSize {
    | Nullable.Value(fontSize) =>
      Style.Array([
        plainStyles,
        Style.Object(dict{"fontSize": JsValue.toUnknown(fontSize)}),
        suffixStyles,
      ])
    | _ => Style.Array([plainStyles, suffixStyles])
    }
  , (plainStyles, suffixStyles, emojiSize))
  let elements = React.useMemo1(() => {
    if noFacets {
      []
    } else {
      let els = []
      let key = ref(0)
      for segment of SdkRichText.segments(richText) {
        let link = SdkRichText.segmentLinkRaw(segment)
        let mention = SdkRichText.segmentMentionRaw(segment)
        let tag = SdkRichText.segmentTagRaw(segment)
        let child = switch mention {
        | Nullable.Value(mention)
          if JsValue.isTruthy(mention) &&
          (JsValue.isTruthy(disableMentionFacetValidation) ||
          LexiconBindings.matches(LexiconBindings.mention, mention)) &&
          !JsValue.isTruthy(disableLinks) =>
          <ProfileHoverCard key={Int.toString(key.contents)} did={mention.did}>
            {React.jsx(
              mentionLink,
              {
                selectable,
                to: `/profile/${mention.did}`,
                style: interactiveStyles,
                dataSet: wordWrap,
                shouldProxy: shouldProxyLinks,
                onPress: onLinkPress,
                children: React.string(SdkRichText.segmentText(segment)),
              },
            )}
          </ProfileHoverCard>
        | _ =>
          switch link {
          | Nullable.Value(link)
            if JsValue.isTruthy(link) && LexiconBindings.matches(LexiconBindings.link, link) =>
            let isValidLink = urlRegex->RegExp.test(link.uri)
            if !isValidLink || JsValue.isTruthy(disableLinks) {
              SdkRichText.segmentText(segment)->UrlHelpers.toShortUrl->React.string
            } else {
              React.jsxKeyed(
                webLink,
                {
                  selectable,
                  to: link.uri,
                  style: interactiveStyles,
                  dataSet: wordWrap,
                  shareOnLongPress: true,
                  shouldProxy: shouldProxyLinks,
                  onPress: onLinkPress,
                  emoji: true,
                  children: SdkRichText.segmentText(segment)->UrlHelpers.toShortUrl->React.string,
                },
                ~key=Int.toString(key.contents),
                (),
              )
            }
          | _ =>
            switch tag {
            | Nullable.Value(tag)
              if !JsValue.isTruthy(disableLinks) &&
              JsValue.isTruthy(enableTags) &&
              JsValue.isTruthy(tag) &&
              LexiconBindings.matches(tagSchema, tag) =>
              <RichTextTag
                key={Int.toString(key.contents)}
                display={SdkRichText.segmentText(segment)}
                tag={tag.tag}
                textStyle=interactiveStyles
                authorHandle
              />
            | _ => React.string(SdkRichText.segmentText(segment))
            }
          }
        }
        els->Array.push(child)->ignore
        key := key.contents + 1
      }
      els
    }
  }, [
    JsValue.toUnknown(noFacets),
    JsValue.toUnknown(authorHandle),
    JsValue.toUnknown(disableLinks),
    JsValue.toUnknown(disableMentionFacetValidation),
    JsValue.toUnknown(enableTags),
    JsValue.toUnknown(interactiveStyles),
    JsValue.toUnknown(onLinkPress),
    JsValue.toUnknown(richText),
    JsValue.toUnknown(selectable),
    JsValue.toUnknown(shouldProxyLinks),
  ])
  let children = noFacets ? React.string(text) : React.array(elements)
  let numberOfLines = emojiOnly ? Nullable.undefined : numberOfLines
  ReactState.useMemo9(() => {
    let children = [children, JsValue.isTruthy(suffix) ? React.string(nbsp) : React.null, suffix]
    if emojiOnly {
      React.jsxs(
        emojiText,
        {
          emoji: true,
          selectable,
          testID,
          style: renderStyle,
          onLayout,
          onTextLayout,
          dataSet: wordWrap,
          children,
        },
      )
    } else {
      React.jsxs(
        limitedText,
        {
          emoji: true,
          selectable,
          testID,
          style: renderStyle,
          numberOfLines,
          onLayout,
          onTextLayout,
          dataSet: wordWrap,
          children,
        },
      )
    }
  }, (
    emojiOnly,
    selectable,
    testID,
    renderStyle,
    numberOfLines,
    onLayout,
    onTextLayout,
    children,
    suffix,
  ))
})

let make = \"RichText"
