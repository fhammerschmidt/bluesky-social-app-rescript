module Style = NativeStyle
module Context = TranslationContext
module PostView = RescriptAtproto.PostView

type props = {hideTranslateLink?: bool, post: PostView.t, postTextStyle?: Style.t}
@get external rawHideTranslateLink: props => Nullable.t<bool> = "hideTranslateLink"
@get external postTextStyle: props => Style.t = "postTextStyle"
@get external rawPost: props => PostView.t = "post"
let xIconOffset = 16.0

// The original production compiler caches this language detection. Keep its
// explicit memo when the lowered conditional would otherwise call it on
// every unrelated render.
let useNeedsTranslation =
  @directive("'use no memo'") (hide, post, language) =>
    React.useMemo3(
      () => !JsValue.isTruthy(hide) && !TranslatedUi.isPostInLanguage(post, [language]),
      (hide, post, language),
    )

let nativeHover = () => RescriptUi.native(Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}))

let hoverStyle = theme => Style.Array([
  nativeHover(),
  RescriptUi.web(
    Style.Array([
      RescriptUi.underline,
      Style.Object(
        dict{
          "textDecorationColor": JsValue.toUnknown(
            RescriptUi.color(theme.RescriptUi.atoms.text_link),
          ),
        },
      ),
    ]),
  ),
])

let panelStyle = theme => Style.Array([
  RescriptUi.pMd,
  RescriptUi.mtSm,
  RescriptUi.border,
  RescriptUi.roundedLg,
  RescriptUi.gapXs,
  Style.Object(RescriptUi.borderContrastHigh(theme.RescriptUi.atoms)),
])

let textStyle = theme => Style.Array([
  RescriptUi.textXs,
  RescriptUi.leadingSnug,
  Style.Object(theme.RescriptUi.atoms.text_contrast_medium),
])

let iconColor = theme => RescriptUi.color(theme.RescriptUi.atoms.text_contrast_medium)

let dismissStyle = () => Style.Array([
  RescriptUi.absolute,
  RescriptUi.z10,
  Style.Object(dict{"top": JsValue.toUnknown(0), "right": JsValue.toUnknown(0)}),
])

let renderIcon = (icon: TEMPLATE.icon, size: string, fill: string) =>
  React.jsx(icon, dict{"size": JsValue.toUnknown(size), "fill": JsValue.toUnknown(fill)})

module TranslationLoading = {
  type props = {}

  let \"TranslationLoading" = React.component((_props: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.mtSm, RescriptUi.alignStart])}>
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
      >
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
        >
          {Lingui.trans(Lingui.msgTag`Translating`)}
        </RescriptUi.Text>
        <TranslatedUi.Loader size=#xs fill={iconColor(theme)} />
      </NativeView>
    </NativeView>
  })

  let make = \"TranslationLoading"
}

module TranslationLink = {
  type props = {translate: Context.translate, initialTranslationParams: Context.params}

  let \"TranslationLink" = React.component((props: props) => {
    let translate = props.translate
    let initialTranslationParams = props.initialTranslationParams
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let handleTranslate = React.useCallback2(
      () => translate(initialTranslationParams)->ignore,
      (initialTranslationParams, translate),
    )
    <NativeView
      style={Style.Array([
        RescriptUi.gapMd,
        RescriptUi.mtSm,
        RescriptUi.alignStart,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapXs,
      ])}
    >
      {React.jsx(
        RescriptUi.rawLink,
        JsObject.assignTwo(
          dict{"role": JsValue.toUnknown(TranslatedUi.isWeb ? "link" : "button")},
          LiveViewerUi.createStaticClick(() => handleTranslate()),
          dict{
            "label": JsValue.toUnknown(l(Lingui.msgTag`Translate`)),
            "hoverStyle": JsValue.toUnknown(hoverStyle(theme)),
            "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop30),
            "children": JsValue.toUnknown(
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_link)])}
              >
                {Lingui.trans(Lingui.msgTag`Translate`)}
              </RescriptUi.Text>,
            ),
          },
        ),
      )}
    </NativeView>
  })

  let make = \"TranslationLink"
}

module TranslationError = {
  type props = {
    translate: Context.translate,
    clearTranslation: unit => unknown,
    message: string,
    initialTranslationParams: Context.params,
  }

  let \"TranslationError" = React.component((props: props) => {
    let translate = props.translate
    let clearTranslation = props.clearTranslation
    let message = props.message
    let initialTranslationParams = props.initialTranslationParams
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let handleFallback = () =>
      translate(
        JsObject.copyWithOverrides(initialTranslationParams, {"forceGoogleTranslate": true}),
      )->ignore
    <NativeView style={panelStyle(theme)}>
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignStart,
          RescriptUi.gapXs,
          Style.Object(dict{"paddingRight": JsValue.toUnknown(xIconOffset)}),
        ])}
      >
        {renderIcon(SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded", "sm", iconColor(theme))}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textXs,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {React.string(message)}
        </RescriptUi.Text>
        <TranslatedUi.DismissButton
          label={l(Lingui.msgTag`Hide translation`)}
          hitSlop=RescriptUi.hitSlop30
          hoverStyle={nativeHover()}
          style={dismissStyle()}
          onPress=clearTranslation
        >
          {renderIcon(SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded", "sm", iconColor(theme))}
        </TranslatedUi.DismissButton>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
        {React.jsx(
          RescriptUi.rawLink,
          JsObject.assignTwo(
            dict{},
            LiveViewerUi.createStaticClick(() => handleFallback()),
            dict{
              "label": JsValue.toUnknown(l(Lingui.msgTag`Try Google Translate`)),
              "hoverStyle": JsValue.toUnknown(hoverStyle(theme)),
              "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop30),
              "children": JsValue.toUnknown(
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textXs,
                    RescriptUi.fontMedium,
                    RescriptUi.leadingSnug,
                    Style.Object(theme.atoms.text_link),
                  ])}
                >
                  {Lingui.trans(Lingui.msgTag`Try Google Translate`)}
                </RescriptUi.Text>,
              ),
            },
          ),
        )}
      </NativeView>
    </NativeView>
  })

  let make = \"TranslationError"
}

module TranslationLanguageSelect = {
  type props = {
    translate: Context.translate,
    resultSourceLanguage: string,
    initialTranslationParams: Context.params,
  }

  let \"TranslationLanguageSelect" = React.component((props: props) => {
    let translate = props.translate
    let resultSourceLanguage = props.resultSourceLanguage
    let initialTranslationParams = props.initialTranslationParams
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    let {translate: l} = Lingui.useLingui()
    let langPrefs = TranslatedUi.useLanguagePrefs()
    let items = React.useMemo2(() => {
      let languages = LanguagePickerUi.languages
      languages
      ->Array.filterWithIndex(
        (lang, index) =>
          !String.startsWith(langPrefs.primaryLanguage, lang.code2) &&
          index == Array.findIndex(languages, other => other.LanguagePickerUi.code2 == lang.code2),
      )
      ->JsArray.sort(
        (a, b) =>
          if a.code2 == resultSourceLanguage {
            -1.0
          } else if b.code2 == resultSourceLanguage {
            1.0
          } else {
            JsString.localeCompareWithLocale(
              LanguagePickerUi.languageName(a, langPrefs.appLanguage),
              LanguagePickerUi.languageName(b, langPrefs.appLanguage),
              langPrefs.appLanguage,
            )
          },
      )
      ->Array.map(
        lang => {
          SettingsScreenUi.Select.label: LanguagePickerUi.languageName(lang, langPrefs.appLanguage),
          value: lang.code2,
        },
      )
    }, (langPrefs, resultSourceLanguage))
    let handleChangeTranslationLanguage = sourceLangCode => {
      TranslatedUi.overrideMetric(
        analytics,
        #"translate:override",
        {
          os: NativeApi.Platform.os,
          possibleSourceLanguages: Context.possibleSourceLanguages(initialTranslationParams),
          expectedSourceLanguage: sourceLangCode,
          expectedTargetLanguage: Context.expectedTargetLanguage(initialTranslationParams),
          resultSourceLanguage,
        },
      )->ignore
      translate(
        Context.sourceParams(
          ~text=Context.text(initialTranslationParams),
          ~expectedTargetLanguage=Context.expectedTargetLanguage(initialTranslationParams),
          ~expectedSourceLanguage=sourceLangCode,
          ~possibleSourceLanguages=Context.possibleSourceLanguages(initialTranslationParams),
        ),
      )->ignore
    }
    <SettingsScreenUi.Select.Root
      value=resultSourceLanguage onValueChange=handleChangeTranslationLanguage
    >
      <TranslatedUi.SelectTrigger label={l(Lingui.msgTag`Change the source language`)}>
        {trigger =>
          React.jsx(
            RescriptUi.rawButton,
            JsObject.assignTwo(
              dict{"label": JsObject.get(JsValue.toUnknown(trigger.props), "accessibilityLabel")},
              trigger.props,
              dict{
                "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop30),
                "hoverStyle": JsValue.toUnknown(nativeHover()),
                "children": JsValue.toUnknown(
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textXs,
                      RescriptUi.fontMedium,
                      RescriptUi.leadingSnug,
                      Style.Object(theme.atoms.text_contrast_high),
                    ])}
                  >
                    {Lingui.trans(Lingui.msgTag`Change`)}
                  </RescriptUi.Text>,
                ),
              },
            ),
          )}
      </TranslatedUi.SelectTrigger>
      <SettingsScreenUi.Select.Content
        label={l(Lingui.msgTag`Select the source language`)}
        renderItem={item =>
          <SettingsScreenUi.Select.Item value=item.value label=item.label>
            <SettingsScreenUi.Select.ItemIndicator />
            <SettingsScreenUi.Select.ItemText>
              {React.string(item.label)}
            </SettingsScreenUi.Select.ItemText>
          </SettingsScreenUi.Select.Item>}
        items
      />
    </SettingsScreenUi.Select.Root>
  })

  let make = \"TranslationLanguageSelect"
}

module TranslationResult = {
  type props = {
    clearTranslation: unit => unknown,
    translate: Context.translate,
    postTextStyle: Style.t,
    resultSourceLanguage: Nullable.t<string>,
    translatedText: string,
    initialTranslationParams: Context.params,
  }

  let \"TranslationResult" = React.component((props: props) => {
    let clearTranslation = props.clearTranslation
    let translate = props.translate
    let postTextStyle = props.postTextStyle
    let resultSourceLanguage = props.resultSourceLanguage
    let translatedText = props.translatedText
    let initialTranslationParams = props.initialTranslationParams
    let theme = RescriptUi.useTheme()
    let langPrefs = TranslatedUi.useLanguagePrefs()
    let {i18n, translate: l} = Lingui.useLingui()
    let langName = if JsValue.isTruthy(resultSourceLanguage) {
      Some(
        LanguagePickerUi.codeToLanguageName(
          Nullable.getUnsafe(resultSourceLanguage),
          Lingui.locale(i18n),
        ),
      )
    } else {
      None
    }
    let fontSize =
      RescriptUi.flattenNativeStyle(postTextStyle)
      ->Nullable.getUnsafe
      ->(style => style.RescriptUi.fontSize)
    <NativeView>
      <NativeView style={panelStyle(theme)}>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.flexWrap,
            Style.Object(dict{"paddingRight": JsValue.toUnknown(xIconOffset)}),
          ])}
        >
          {switch langName {
          | Some(name) if JsValue.isTruthy(name) =>
            <>
              <RescriptUi.Text style={textStyle(theme)}>
                {React.string(name)}
                {React.string(" ")}
              </RescriptUi.Text>
              {renderIcon(
                SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded",
                "xs",
                iconColor(theme),
              )}
              <RescriptUi.Text style={textStyle(theme)}>
                {React.string(" ")}
                {React.string(
                  LanguagePickerUi.codeToLanguageName(
                    langPrefs.primaryLanguage,
                    langPrefs.appLanguage,
                  ),
                )}
              </RescriptUi.Text>
            </>
          | _ =>
            <RescriptUi.Text style={textStyle(theme)}>
              {Lingui.trans(Lingui.msgTag`Translated`)}
            </RescriptUi.Text>
          }}
          {switch resultSourceLanguage {
          | Nullable.Value(sourceLanguage) =>
            <>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textXs,
                  RescriptUi.fontMedium,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(" ")}
                {React.string("·")}
                {React.string(" ")}
              </RescriptUi.Text>
              <TranslationLanguageSelect
                resultSourceLanguage=sourceLanguage translate initialTranslationParams
              />
            </>
          | _ => ReactElements.falseNode
          }}
          <TranslatedUi.DismissButton
            label={l(Lingui.msgTag`Hide translation`)}
            hitSlop=RescriptUi.hitSlop30
            hoverStyle={nativeHover()}
            style={dismissStyle()}
            onPress=clearTranslation
          >
            {renderIcon(SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded", "sm", iconColor(theme))}
          </TranslatedUi.DismissButton>
        </NativeView>
        <RescriptUi.Text
          emoji=true
          selectable=true
          style={Style.Array([
            RescriptUi.leadingSnug,
            Style.Object(dict{"fontSize": JsValue.toUnknown(fontSize)}),
          ])}
        >
          {React.string(translatedText)}
        </RescriptUi.Text>
      </NativeView>
    </NativeView>
  })

  let make = \"TranslationResult"
}

let \"TranslatedPost" = React.component((props: props) => {
  let rawHide = rawHideTranslateLink(props)
  let hideTranslateLink = rawHide === Nullable.undefined ? Nullable.make(false) : rawHide
  let post = rawPost(props)
  let rawStyle = postTextStyle(props)
  let postTextStyle = rawStyle === Style.Undefined ? RescriptUi.textMd : rawStyle
  let langPrefs = TranslatedUi.useLanguagePrefs()
  let translation = Translation.useTranslate(Context.optionsForKey(~key=PostView.uri(post)))
  let clearTranslation = Context.clearTranslation(translation)
  let translate = Context.translate(translation)
  let translationState = Context.translationState(translation)
  let record = React.useMemo1(
    () =>
      LexiconBindings.isType(PostPresentationUi.postSchema, PostView.record(post))
        ? PostPresentationUi.nullableRecord(post)
        : Nullable.undefined,
    [post],
  )
  let initialTranslationParams = React.useMemo3(() => {
    let text = switch record {
    | Nullable.Value(record) =>
      let text = TranslatedUi.recordText(record)
      JsValue.isTruthy(text) ? text : ""
    | _ => ""
    }
    Context.basicParams(
      ~text,
      ~expectedTargetLanguage=langPrefs.primaryLanguage,
      ~possibleSourceLanguages=TranslatedUi.getPostLanguageTags(post),
    )
  }, (post, record, langPrefs))
  let needsTranslation = useNeedsTranslation(hideTranslateLink, post, langPrefs.primaryLanguage)
  switch translationState {
  | Context.Loading(_) => <TranslationLoading />
  | Success({translatedText, sourceLanguage}) =>
    <TranslationResult
      translate
      clearTranslation
      initialTranslationParams
      postTextStyle
      resultSourceLanguage={switch sourceLanguage {
      | Nullable.Value(_) => sourceLanguage
      | _ => Nullable.null
      }}
      translatedText
    />
  | Error({message}) =>
    <TranslationError translate clearTranslation initialTranslationParams message />
  | Idle(_) =>
    needsTranslation
      ? <TranslationLink translate initialTranslationParams />
      : ReactElements.falseNode
  }
})

let make = \"TranslatedPost"
