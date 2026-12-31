module Style = NativeStyle
module Ui = RescriptUi

type colorMode = [#system | #light | #dark]

type innerProps = {
  postAuthor: ProfileModeration.view,
  postCid: string,
  postUri: string,
  record: PostPresentationUi.postRecord,
  timestamp: string,
}

type props = {control: DialogTypes.control, ...innerProps}

@module("#/lib/constants") external embedScript: string = "EMBED_SCRIPT"
@module("#/lib/strings/time") external niceDate: (Lingui.i18n, string) => string = "niceDate"

/**
 * Based on a snippet of code from React, which itself was based on the escape-html library.
 * Copyright (c) Meta Platforms, Inc. and affiliates
 * Copyright (c) 2012-2013 TJ Holowaychuk
 * Copyright (c) 2015 Andreas Lubbe
 * Copyright (c) 2015 Tiancheng "Timothy" Gu
 * Licensed as MIT.
 */
let escapeHtml = (value: string) =>
  String.replaceRegExpBy0Unsafe(JsValue.toString(value), /["'&<>]/g, (
    ~match,
    ~offset as _,
    ~input as _,
  ) =>
    switch match {
    | "\"" => "&quot;"
    | "&" => "&amp;"
    | "'" => "&#x27;"
    | "<" => "&lt;"
    | ">" => "&gt;"
    | _ => match
    }
  )

let toEmbedUrl = href => UrlHelpers.toShareUrl(href) ++ "?ref_src=embed"

let makeSnippet = (
  i18n,
  {postAuthor, postCid, postUri, record, timestamp}: innerProps,
  colorMode: colorMode,
) => {
  let lang = switch record.langs {
  | Nullable.Value(langs) if Array.length(langs) > 0 => Array.getUnsafe(langs, 0)
  | _ => ""
  }
  let did = ProfileModeration.did(postAuthor)
  let handle = ProfileModeration.handle(postAuthor)
  let profileHref = toEmbedUrl(`/profile/${did}`)
  let rkey = RescriptAtproto.AtUri.make(postUri)->RescriptAtproto.AtUri.rkey
  let href = toEmbedUrl(`/profile/${did}/post/${rkey}`)
  let displayName = switch ProfileModeration.displayName(postAuthor) {
  | Some(name) if name != "" => name
  | _ => handle
  }
  // x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x
  // DO NOT ADD ANY NEW INTERPOLATIONS BELOW WITHOUT ESCAPING THEM!
  // Also, keep this code synced with the bskyembed code in landing.tsx.
  // x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x-x
  let embedLink = JsValue.isTruthy(PostPresentationUi.recordEmbed(record))
    ? `<br><br><a href="${escapeHtml(href)}">[image or embed]</a>`
    : ""
  `<blockquote class="bluesky-embed" data-bluesky-uri="${escapeHtml(
      postUri,
    )}" data-bluesky-cid="${escapeHtml(postCid)}" data-bluesky-embed-color-mode="${escapeHtml(
      colorMode :> string,
    )}"><p lang="${escapeHtml(lang)}">${escapeHtml(
      record.text,
    )}${embedLink}</p>&mdash; ${escapeHtml(displayName)} (<a href="${escapeHtml(
      profileHref,
    )}">@${escapeHtml(handle)}</a>) <a href="${escapeHtml(href)}">${escapeHtml(
      niceDate(i18n, timestamp),
    )}</a></blockquote><script async src="${embedScript}" charset="utf-8"></script>`
}

module Inner = {
  @react.componentWithProps
  let make = ({postAuthor, postCid, postUri, record, timestamp}: innerProps) => {
    let theme = Ui.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let (copied, setCopied) = ReactState.useBoolState(false)
    let (showCustomisation, setShowCustomisation) = React.useState(() => false)
    let (colorMode, setColorMode) = ReactState.useVariantState((#system: colorMode))
    React.useEffect1(() => {
      if copied {
        let timeout = Timer.setTimeout(() => setCopied(false), 2000.)
        Some(() => Timer.clearTimeout(timeout))
      } else {
        None
      }
    }, [copied])
    let snippet = React.useMemo7(
      () => makeSnippet(i18n, {postAuthor, postCid, postUri, record, timestamp}, colorMode),
      (i18n, postUri, postCid, record, timestamp, postAuthor, colorMode),
    )
    <Dialog.InnerView
      label={translate(Lingui.msgTag`Embed post`)}
      style={Style.Array([Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(500.)}))])}
    >
      <NativeView style={Style.Array([Ui.gapLg])}>
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Typography.TextView style={Style.Array([Ui.text2xl, Ui.fontBold])}>
            {Lingui.trans(Lingui.msgTag`Embed post`)}
          </Typography.TextView>
          <Typography.TextView
            style={Style.Array([
              Ui.textMd,
              Style.Object(theme.atoms.text_contrast_medium),
              Ui.leadingSnug,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Embed this post in your website. Simply copy the following snippet and paste it into the HTML code of your website.`,
            )}
          </Typography.TextView>
        </NativeView>
        <NativeView
          style={Style.Array([
            Ui.border,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(dict{"borderRadius": JsValue.toUnknown(18.)}),
          ])}
        >
          <Button
            label={showCustomisation
              ? translate(Lingui.msgTag`Hide customization options`)
              : translate(Lingui.msgTag`Show customization options`)}
            color=#secondary
            variant=#ghost
            size=#small
            shape=#default
            onPress={_ => setShowCustomisation(value => !value)}
            style={Style.Array([
              Ui.justifyStart,
              showCustomisation ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
            ])}
          >
            <Button.Icon
              icon={showCustomisation
                ? SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded"
                : SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded"}
            />
            <Button.Text>{Lingui.trans(Lingui.msgTag`Customization options`)}</Button.Text>
          </Button>
          {if showCustomisation {
            <NativeView style={Style.Array([Ui.gapSm, Ui.pMd])}>
              <Typography.TextView
                style={Style.Array([
                  Style.Object(theme.atoms.text_contrast_medium),
                  Ui.fontSemiBold,
                ])}
              >
                {Lingui.trans(Lingui.msgTag`Color theme`)}
              </Typography.TextView>
              <SegmentedControl.RootView
                label={translate(Lingui.msgTag`Color mode`)}
                kind=#radio
                value={colorMode :> string}
                onChange={value =>
                  switch value {
                  | "light" => setColorMode(#light)
                  | "dark" => setColorMode(#dark)
                  | _ => setColorMode(#system)
                  }}
              >
                <SegmentedControl.ItemView value="system" label={translate(Lingui.msgTag`System`)}>
                  <SegmentedControl.ItemTextView>
                    {Lingui.trans(Lingui.msgTag`System`)}
                  </SegmentedControl.ItemTextView>
                </SegmentedControl.ItemView>
                <SegmentedControl.ItemView value="light" label={translate(Lingui.msgTag`Light`)}>
                  <SegmentedControl.ItemTextView>
                    {Lingui.trans(Lingui.msgTag`Light`)}
                  </SegmentedControl.ItemTextView>
                </SegmentedControl.ItemView>
                <SegmentedControl.ItemView value="dark" label={translate(Lingui.msgTag`Dark`)}>
                  <SegmentedControl.ItemTextView>
                    {Lingui.trans(Lingui.msgTag`Dark`)}
                  </SegmentedControl.ItemTextView>
                </SegmentedControl.ItemView>
              </SegmentedControl.RootView>
            </NativeView>
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
        <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm])}>
          <NativeView style={Style.Array([Ui.flex1])}>
            <TextField.RootComponent>
              <TextField.IconComponent
                icon={SvgIconCodeBrackets.\"CodeBrackets_Stroke2_Corner0_Rounded"}
              />
              <TextField.InputView
                label={translate(Lingui.msgTag`Embed HTML code`)}
                editable=false
                selection={{start: 0, end: String.length(snippet)}}
                value=snippet
              />
            </TextField.RootComponent>
          </NativeView>
          <Button
            label={translate(Lingui.msgTag`Copy code`)}
            color=#primary
            size=#large
            onPress={_ => {
              BrowserSharing.navigator
              ->BrowserSharing.clipboard
              ->BrowserSharing.writeText(snippet)
              ->ignore
              setCopied(true)
            }}
          >
            {if copied {
              <>
                <Button.Icon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} />
                <Button.Text>{Lingui.trans(Lingui.msgTag`Copied!`)}</Button.Text>
              </>
            } else {
              <Button.Text>{Lingui.trans(Lingui.msgTag`Copy code`)}</Button.Text>
            }}
          </Button>
        </NativeView>
      </NativeView>
      <Dialog.CloseView />
    </Dialog.InnerView>
  }
}

@react.componentWithProps
let make = ({control, postAuthor, postCid, postUri, record, timestamp}: props) =>
  <Dialog.OuterView control>
    <Dialog.HandleView />
    <Inner postAuthor postCid postUri record timestamp />
  </Dialog.OuterView>

let make = React.memo(make)
let \"EmbedDialog" = make
