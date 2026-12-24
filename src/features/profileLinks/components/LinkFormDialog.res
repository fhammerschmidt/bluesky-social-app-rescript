module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

let showCounterFrom = 20

// Keep the named ICU placeholder from the original message.
let characterCounterLabel = (l, title, \"MAX_TITLE_LENGTH") =>
  l(
    Lingui.msgTag`${Lingui.Number(title->String.length->Int.toFloat)} out of ${Lingui.Number(
      \"MAX_TITLE_LENGTH",
    )} characters`,
  )

// Drop a site's tagline and cut to the last whole word that fits.
let suggestTitle = pageTitle => {
  let first =
    pageTitle
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.getOr("")
    ->String.splitByRegExp(/\s+[|\-\u2013\u2014\u00b7]\s+|:\s+/)
    ->Array.get(0)
    ->Option.flatMap(x => x)
    ->Option.getOr("")
  let trimmed = first->String.trim
  if trimmed->String.length <= ProfileLinkTypes.maxTitleLength {
    trimmed
  } else {
    let cut = trimmed->String.slice(~start=0, ~end=ProfileLinkTypes.maxTitleLength)
    let lastSpace = cut->String.lastIndexOf(" ")
    (lastSpace > 0 ? cut->String.slice(~start=0, ~end=lastSpace) : cut)->String.trim
  }
}

type reachability = [#unchecked | #checking | #reachable | #unreachable]
type linkError = [#invalid | #blocked | #shortener | #duplicate | #insecure]

type innerProps = {
  link: Nullable.t<ProfileLinkTypes.profileLink>,
  existingUrls: array<string>,
  onSave: ProfileLinkTypes.profileLink => unit,
  onRemove: option<unit => unit>,
}

let linkFormInner = React.component(({link, existingUrls, onSave, onRemove}: innerProps) => {
  let control = AfterReportUi.useDialogContext()
  let l = Lingui.useLingui().translate
  let theme = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let palette = Palette.useSupportPalette()
  let uploadLinkIcon = ProfileLinkFormUi.useUploadLinkIcon()
  let supportedSitesControl = BadgeUi.useDialogControl()
  let current = link->Nullable.toOption
  let isEditing = current->Option.isSome
  let startingInput =
    current->Option.mapOr("", link => ProfileLinkProviders.formatLinkUrl(link.url))
  let (input, setInput) = Bindings.ReactState.useStringState(startingInput)
  let (touched, setTouched) = Bindings.ReactState.useBoolState(false)
  let (title, setTitle) = Bindings.ReactState.StringUpdate.useState(
    current
    ->Option.flatMap(link => link.title)
    ->Nullable.fromOption
    ->Nullable.toOption
    ->Option.getOr(""),
  )
  let (reachability, setReachability) = Bindings.ReactState.useVariantState(
    (#unchecked: reachability),
  )
  let (error, setError) = Bindings.ReactState.useOptionalVariantState((None: option<linkError>))
  let validation = ProfileLinkProviders.validateLinkInput(input)
  let provider = validation.provider
  let targetUrl = switch current {
  | Some(link) if input->String.trim == startingInput => Null.make(link.url)
  | _ => validation.url
  }
  let autoTitle = React.useRef("")
  React.useEffect4(() => {
    switch targetUrl {
    | Null.Value(url)
      if Bindings.JsValue.isTruthy(url) &&
      provider->Option.isNone &&
      !validation.isShortener &&
      !validation.isInsecure =>
      let cancelled = ref(false)
      ProfileLinkFormUi.getLinkMeta(url, 8000.)
      ->Bindings.JsPromise.thenDo(
        meta => {
          if !cancelled.contents && !Bindings.JsValue.isTruthy(meta.ProfileLinkFormUi.error) {
            setReachability(#reachable)
            let title =
              meta.view
              ->Nullable.toOption
              ->Option.flatMap(view => view.external_->Nullable.toOption)
              ->Option.flatMap(ext => ext.title)
              ->Option.filter(Bindings.JsValue.isTruthy)
              ->Option.orElse(meta.title)
            let suggestion = suggestTitle(title)
            if Bindings.JsValue.isTruthy(suggestion) {
              let previousAuto = autoTitle.current
              autoTitle.current = suggestion
              setTitle(
                Modify(
                  prev =>
                    Bindings.JsValue.isTruthy(prev->String.trim) && prev != previousAuto
                      ? prev
                      : suggestion,
                ),
              )
            }
          }
        },
      )
      ->ignore
      Some(() => cancelled := true)
    | _ => None
    }
  }, (targetUrl, provider, validation.isShortener, validation.isInsecure))
  let nextTitle = Some(title->String.trim)->Option.filter(Bindings.JsValue.isTruthy)
  let isUnchanged = switch current {
  | Some(link) => targetUrl === Null.make(link.url) && nextTitle === link.title
  | None => false
  }
  let canSave =
    !validation.isEmpty && !validation.isInsecure && !isUnchanged && reachability != #checking
  let save = async () => {
    if canSave {
      switch targetUrl {
      | Null.Value(url) if Bindings.JsValue.isTruthy(url) =>
        if validation.isShortener {
          setError(Some(#shortener))
          ax->PostUi.metric(
            "profile:links:rejected",
            dict{
              "reason": Bindings.JsValue.toUnknown("shortener"),
              "domain": Bindings.JsValue.toUnknown(ProfileLinkProviders.getLinkHost(url)),
            },
          )
        } else {
          let normalized = ProfileLinkProviders.normalizeProfileLinkUrl(url)
          let duplicate =
            existingUrls->Array.some(existing =>
              ProfileLinkProviders.normalizeProfileLinkUrl(existing) === normalized
            )
          if duplicate {
            setError(Some(#duplicate))
          } else {
            let isNewDestination = Some(url) !== current->Option.map(link => link.url)
            let needsCheck = isNewDestination && reachability == #unchecked
            let needsIcon = provider->Option.isNone
            let icon = ref(isNewDestination ? None : current->Option.flatMap(link => link.icon))
            let iconUrl = ref(
              isNewDestination ? None : current->Option.flatMap(link => link.iconUrl),
            )
            let blocked = if needsCheck || needsIcon || isNewDestination {
              setReachability(#checking)
              let (meta, uploaded, safelinkAction) = await Bindings.JsPromise.all3OptionalNullable((
                needsCheck ? Some(ProfileLinkFormUi.getLinkMeta(url, 8000.)) : None,
                needsIcon ? Some(uploadLinkIcon(url)) : None,
                isNewDestination ? Some(Safelink.checkSafelink(url)) : None,
              ))
              if safelinkAction === Nullable.make(#block) {
                setReachability(#unchecked)
                setError(Some(#blocked))
                ax->PostUi.metric(
                  "profile:links:rejected",
                  dict{"reason": Bindings.JsValue.toUnknown("safelink")},
                )
                true
              } else if (
                meta
                ->Nullable.toOption
                ->Option.mapOr(false, m => Bindings.JsValue.isTruthy(m.ProfileLinkFormUi.error))
              ) {
                setReachability(#unreachable)
                true
              } else {
                switch uploaded {
                | Nullable.Value(uploaded) if Bindings.JsValue.isTruthy(uploaded) =>
                  icon := Some(uploaded.icon)
                  iconUrl := Some(uploaded.previewUrl)
                | _ => ()
                }
                false
              }
            } else {
              false
            }
            if !blocked {
              let saved = ProfileLinkFormUi.savedLink(
                ~url,
                ~title=?nextTitle,
                ~icon=?icon.contents->Option.filter(Bindings.JsValue.isTruthy),
                ~iconUrl=?iconUrl.contents->Option.filter(Bindings.JsValue.isTruthy),
                ~uri=?current
                ->Option.flatMap(link => link.uri)
                ->Option.filter(Bindings.JsValue.isTruthy),
                (),
              )
              control->BadgeUi.closeThen(() => onSave(saved))
            }
          }
        }
      | _ => setError(Some(#invalid))
      }
    }
  }
  let shownError = validation.isInsecure ? Some(#insecure) : error
  let errorText = switch shownError {
  | Some(#invalid) =>
    Some(l(Lingui.msgTag`That doesn’t look like a link. Try something like yoursite.com.`))
  | Some(#blocked) =>
    Some(
      l(Lingui.msgTag`This link can’t be added. It goes to a site that’s blocked on Bluesky.`),
    )
  | Some(#shortener) =>
    Some(l(Lingui.msgTag`Short links can’t be added. Use the full link instead.`))
  | Some(#insecure) =>
    Some(l(Lingui.msgTag`Only secure links can be added. Use a link that starts with https://.`))
  | Some(#duplicate) => Some(l(Lingui.msgTag`You’ve already added this link.`))
  | _ if reachability == #unreachable =>
    Some(l(Lingui.msgTag`We couldn’t reach this link. Check it, or save anyway.`))
  | _ => None
  }
  let closeInset = ProfileLinkFormUi.isLiquidGlass
    ? ProfileLinkFormUi.space2xl
    : ProfileLinkFormUi.spaceXl
  let openSupportedSites = async () => {
    await Bindings.NativeKeyboardController.dismiss()
    supportedSitesControl->BadgeUi.openDialog
  }
  <BadgeUi.DialogScrollableInner
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(480)}))}
    label={isEditing ? l(Lingui.msgTag`Edit link`) : l(Lingui.msgTag`Add a link`)}
  >
    <ProfileLinkFormUi.CancelButton
      label={l(Lingui.msgTag`Cancel`)}
      size=#small
      shape=#round
      color=#secondary
      onPress={() => control->BadgeUi.close}
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.z10,
        Style.Object(
          dict{
            "top": Bindings.JsValue.toUnknown(closeInset),
            "right": Bindings.JsValue.toUnknown(closeInset),
          },
        ),
      ])}
    >
      <ProfileLinkDialogUi.ButtonIcon
        icon={SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded"}
      />
    </ProfileLinkFormUi.CancelButton>
    <Bindings.NativeView style={Style.Array([RescriptUi.gap2xl, RescriptUi.mtSm])}>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2xl,
            RescriptUi.fontBold,
            RescriptUi.leadingTight,
            Style.Object(dict{"paddingRight": Bindings.JsValue.toUnknown(48)}),
          ])}
        >
          {isEditing
            ? Lingui.trans(Lingui.msg({message: "Edit link"}))
            : Lingui.trans(Lingui.msg({message: "Add a link"}))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {Lingui.transWithComponents(
            Lingui.msg({
              message: "Links show as buttons under your bio. Links to support sites like Ko-fi or Patreon show as a green button. <0>View all support sites</0>",
            }),
            dict{
              "0": React.jsx(
                ProfileLinkFormUi.inlineLink,
                dict{
                  "label": Bindings.JsValue.toUnknown(l(Lingui.msgTag`View all support sites`)),
                  "style": Bindings.JsValue.toUnknown(
                    Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug]),
                  ),
                  ...ProfileLinkFormUi.createStaticClick(() => openSupportedSites()->ignore),
                  "children": Bindings.JsValue.toUnknown(React.string("View all support sites")),
                },
              ),
            },
          )}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapLg])}>
        <Bindings.NativeView>
          <ProfileLinkDialogUi.LabelText>
            {Lingui.trans(Lingui.msg({message: "Link"}))}
          </ProfileLinkDialogUi.LabelText>
          <ProfileLinkFormUi.FieldRoot isInvalid={Bindings.JsValue.isTruthy(errorText)}>
            <TextFieldUi.Icon icon={SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"} />
            <ProfileLinkFormUi.Input
              testID="profileLinkUrlInput"
              label={l(Lingui.msgTag`Link`)}
              placeholder="yoursite.com"
              value=input
              onChangeText={value => {
                setInput(value)
                setTouched(true)
                setReachability(#unchecked)
                setError(None)
              }}
              autoFocus=true
              autoCapitalize=#none
              autoCorrect=false
              autoComplete=#url
              keyboardType=#url
              returnKeyType=#done
              onSubmitEditing={() => save()->ignore}
            />
          </ProfileLinkFormUi.FieldRoot>
          {switch (errorText, provider) {
          | (Some(text), _) if Bindings.JsValue.isTruthy(text) =>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.mtXs,
                RescriptUi.textSm,
                Style.Object(
                  dict{"color": Bindings.JsValue.toUnknown(theme.palette->RescriptUi.negative500)},
                ),
              ])}
            >
              {React.string(text)}
            </RescriptUi.Text>
          | (_, Some(provider)) if touched =>
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignStart,
                RescriptUi.gapXs,
                RescriptUi.mtXs,
              ])}
            >
              {React.jsx(
                ProviderLogo.make,
                dict{
                  "provider": Bindings.JsValue.toUnknown(provider),
                  "size": Bindings.JsValue.toUnknown("xs"),
                  "style": Bindings.JsValue.toUnknown(
                    dict{
                      "color": Bindings.JsValue.toUnknown(palette.tintText),
                      "marginTop": Bindings.JsValue.toUnknown(2),
                    },
                  ),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  Style.Object(dict{"color": Bindings.JsValue.toUnknown(palette.tintText)}),
                ])}
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: Lingui.macroTemplate`${Lingui.Text(
                      provider.name,
                    )} is a recognized support link. It gets the green support button.`,
                  }),
                )}
              </RescriptUi.Text>
            </Bindings.NativeView>
          | _ => React.null
          }}
        </Bindings.NativeView>
        <Bindings.NativeView>
          <ProfileLinkDialogUi.LabelText>
            {Lingui.trans(Lingui.msg({message: "Title (optional)"}))}
          </ProfileLinkDialogUi.LabelText>
          <ProfileLinkFormUi.FieldRoot>
            <ProfileLinkFormUi.Input
              testID="profileLinkTitleInput"
              label={l(Lingui.msgTag`Title`)}
              placeholder={switch provider {
              | Some(provider) => l(Lingui.msgTag`Support on ${Lingui.Text(provider.name)}`)
              | _ => l(Lingui.msgTag`e.g. Portfolio`)
              }}
              value=title
              onChangeText={value => setTitle(Set(value))}
              maxLength={ProfileLinkTypes.maxTitleLength}
              autoCapitalize=#words
              returnKeyType=#done
              onSubmitEditing={() => save()->ignore}
            />
            {title->String.length >= showCounterFrom
              ? <ProfileLinkFormUi.SuffixText
                  label={characterCounterLabel(
                    l,
                    title,
                    ProfileLinkTypes.maxTitleLength->Int.toFloat,
                  )}
                  style={Style.Array([
                    RescriptUi.textSm,
                    Style.Object(theme.atoms->RescriptUi.textContrastLow),
                    Style.Object(dict{"paddingRight": Bindings.JsValue.toUnknown(0)}),
                  ])}
                >
                  {React.string(
                    `${title
                      ->String.length
                      ->Int.toString}/${ProfileLinkTypes.maxTitleLength->Int.toString}`,
                  )}
                </ProfileLinkFormUi.SuffixText>
              : React.null}
          </ProfileLinkFormUi.FieldRoot>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <ProfileLinkFormUi.SaveButton
          testID="profileLinkSaveBtn"
          label={reachability == #unreachable
            ? l(Lingui.msgTag`Save anyway`)
            : isEditing
            ? l(Lingui.msgTag`Save changes`)
            : l(Lingui.msgTag`Add link`)}
          onPress={() => save()->ignore}
          disabled={!canSave}
          size=#large
          color=#primary
          style={Style.Array([
            provider->Option.isSome
              ? Style.Object(dict{"backgroundColor": Bindings.JsValue.toUnknown(palette.bg)})
              : Style.Undefined,
            !canSave ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}) : Style.False,
          ])}
          hoverStyle={provider->Option.map(_ => dict{"backgroundColor": palette.bgHover})}
        >
          <BadgeUi.ButtonText>
            {reachability == #unreachable
              ? Lingui.trans(Lingui.msg({message: "Save anyway"}))
              : isEditing
              ? Lingui.trans(Lingui.msg({message: "Save changes"}))
              : Lingui.trans(Lingui.msg({message: "Add link"}))}
          </BadgeUi.ButtonText>
          {reachability == #checking
            ? <ProfileLinkDialogUi.ButtonIcon icon={ProfileLinkFormUi.loaderIcon} />
            : React.null}
        </ProfileLinkFormUi.SaveButton>
        {switch onRemove {
        | Some(onRemove) =>
          <ProfileLinkFormUi.RemoveButton
            testID="profileLinkRemoveBtn"
            label={l(Lingui.msgTag`Remove link`)}
            onPress={() => control->BadgeUi.closeThen(onRemove)}
            size=#large
            color=#negative_subtle
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Remove link"}))}
            </BadgeUi.ButtonText>
          </ProfileLinkFormUi.RemoveButton>
        | None => React.null
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
    <SupportedSitesDialog control=supportedSitesControl />
  </BadgeUi.DialogScrollableInner>
})

type props = {
  control: BadgeUi.dialogControl,
  link: Nullable.t<ProfileLinkTypes.profileLink>,
  existingUrls: array<string>,
  onSave: ProfileLinkTypes.profileLink => unit,
  onRemove?: unit => unit,
}

let make = React.component(({control, link, existingUrls, onSave, ?onRemove}: props) =>
  <ProfileLinkFormUi.Outer
    control webOptions={{alignCenter: true}} nativeOptions={{preventExpansion: true}}
  >
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {React.jsx(linkFormInner, {link, existingUrls, onSave, onRemove})}
  </ProfileLinkFormUi.Outer>
)

let \"LinkFormDialog" = make
