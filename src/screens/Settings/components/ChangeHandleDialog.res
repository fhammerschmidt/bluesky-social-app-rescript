module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module U = RescriptUi
module Ui = ChangeHandleUi
module Animation = Bindings.Reanimated
module Q = Bindings.ReactQuery
type props = {control: BadgeUi.dialogControl}

@module("./DidMismatchErrorNative") @instanceOf("DidMismatchError")
type didMismatch = private JsError.t

@module("./DidMismatchErrorNative") @new
external mismatchError: string => didMismatch = "DidMismatchError"

@get external receivedDid: didMismatch => string = "did"
@@warning("-37")

@unboxed
type verifyReason =
  | Mismatch(didMismatch)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

let useChangeHandle = (refreshSession, control, account: option<BadgeUi.account>, queryClient) =>
  Ui.useUpdateHandleMutation({
    onSuccess: _ => {
      account->Option.forEach(account =>
        Q.invalidateQueries(queryClient, {queryKey: Ui.profileKey(account.did)})->ignore
      )
      refreshSession()->Bindings.JsPromise.thenDo(_ => BadgeUi.close(control))->ignore
    },
  })

module SuccessMessage = {
  type props = {text: string}

  let make = React.component(({text}: props) => {
    let {gtMobile} = VerificationUi.useBreakpoints()
    let t = U.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        U.flex1,
        U.gapMd,
        U.flexRow,
        U.justifyCenter,
        U.alignCenter,
        gtMobile ? U.pxMd : U.pxSm,
        U.pyXs,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([
          Style.Object(
            dict{"height": Bindings.JsValue.toUnknown(20), "width": Bindings.JsValue.toUnknown(20)},
          ),
          U.roundedFull,
          U.alignCenter,
          U.justifyCenter,
          Style.Object(
            dict{"backgroundColor": Bindings.JsValue.toUnknown(U.positive500(t.palette))},
          ),
        ])}
      >
        <Ui.Check fill={U.white(t.palette)} size=#xs />
      </Bindings.NativeView>
      <U.Text style={Style.Array([U.textMd])}>{React.string(text)}</U.Text>
    </Bindings.NativeView>
  })
}

module ChangeHandleError = {
  type props = {error: Bindings.JsPromise.reason}

  let make = React.component(({error}: props) => {
    let {translate: l} = Lingui.useLingui()
    let fallback = l(Lingui.msgTag`Failed to change handle. Please try again.`)
    let message = switch error {
    | Bindings.JsPromise.Error(err) =>
      if String.startsWith(JsError.message(err), "Handle already taken") {
        l(Lingui.msgTag`Handle already taken. Please try a different one.`)
      } else if JsError.message(err) == "Reserved handle" {
        l(Lingui.msgTag`This handle is reserved. Please try a different one.`)
      } else if JsError.message(err) == "Handle too long" {
        l(Lingui.msgTag`Handle too long. Please try a shorter one.`)
      } else if JsError.message(err) == "Input/handle must be a valid handle" {
        l(Lingui.msgTag`Invalid handle. Please try a different one.`)
      } else if JsError.message(err) == "Rate Limit Exceeded" {
        l(
          Lingui.msgTag`Rate limit exceeded – you've tried to change your handle too many times in a short period. Please wait a minute before trying again.`,
        )
      } else {
        fallback
      }
    | _ => fallback
    }
    <Ui.Admonition kind=#error>{React.string(message)}</Ui.Admonition>
  })
}

module ProvidedHandlePage = {
  type props = {serviceInfo: Ui.serviceInfo, goToOwnHandle: unit => unit}

  let make = React.component(({serviceInfo, goToOwnHandle}: props) => {
    let {translate: l} = Lingui.useLingui()
    let (subdomain, setSubdomain) = Bindings.ReactState.useStringState("")
    let {refreshSession} = AccountSecurityUi.useSessionApi()
    let control = ComposerSettingsUi.useDialogContext()
    let account = BadgeUi.useSession()->BadgeUi.currentAccount
    let queryClient = Q.useQueryClient()
    let profile = Ui.useCurrentAccountProfile()
    let verification = VerificationState.useSimpleVerificationState({profile: ?profile})
    let {mutate: changeHandle, isPending, error, isSuccess} = useChangeHandle(
      refreshSession,
      control,
      account,
      queryClient,
    )
    let host = serviceInfo.availableUserDomains->Array.getUnsafe(0)
    let validation = React.useMemo2(
      () => Handles.validateServiceHandle(subdomain, host),
      (subdomain, host),
    )
    let isInvalid =
      !validation.handleChars || !validation.hyphenStartOrEnd || !validation.totalLength
    <Animation.LayoutConfig skipEntering=true>
      <Bindings.NativeView style={Style.Array([U.flex1, U.gapMd])}>
        {isSuccess
          ? <Animation.View entering=Animation.fadeIn exiting=Animation.fadeOut>
              <SuccessMessage text={l(Lingui.msgTag`Handle changed!`)} />
            </Animation.View>
          : Bindings.ReactElements.falseNode}
        {Bindings.JsValue.isTruthy(error)
          ? <Animation.View entering=Animation.fadeIn exiting=Animation.fadeOut>
              <ChangeHandleError error />
            </Animation.View>
          : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(error))}
        <Animation.LayoutTransitionView
          layout={U.nativeAnimation(Animation.linearTransition)}
          style={Style.Array([U.flex1, U.gapMd])}
        >
          {verification.isVerified && verification.role == #default
            ? <Ui.Admonition kind=#error>
                {Lingui.transWithComponents(
                  Lingui.msg({
                    message: "You are verified. You will lose your verification status if you change your handle. <0>Learn more.</0>",
                  }),
                  dict{
                    "0": <Ui.InlineLinkText
                      label={l(
                        Lingui.msg({message: "Learn more", context: "english-only-resource"}),
                      )}
                      to=Ui.verificationAnnouncement
                    />,
                  },
                )}
              </Ui.Admonition>
            : Bindings.ReactElements.falseNode}
          <Bindings.NativeView>
            <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`New handle`)}</TextFieldUi.LabelText>
            <TextFieldUi.Root isInvalid>
              <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
              <Ui.Input
                editable={!isPending}
                value=subdomain
                onChangeText={text => setSubdomain(text)}
                label={l(Lingui.msgTag`New handle`)}
                placeholder={l(Lingui.msgTag`e.g. alice`)}
                autoCapitalize=#none
                autoCorrect=false
              />
              <TextFieldUi.SuffixText
                label=host
                style={Style.Array([
                  Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown("40%")}),
                ])}
              >
                {React.string(host)}
              </TextFieldUi.SuffixText>
            </TextFieldUi.Root>
          </Bindings.NativeView>
          <U.Text>
            {Lingui.transWithComponents(
              Lingui.msgTag`Your full handle will be <0>@${Lingui.Text(
                Handles.createFullHandle(subdomain, host),
              )}</0>`,
              dict{"0": <Ui.TextPlaceholder style={Style.Array([U.fontSemiBold])} />},
            )}
          </U.Text>
          <Ui.Button
            label={l(Lingui.msgTag`Save new handle`)}
            variant=#solid
            size=#large
            color={validation.overall ? #primary : #secondary}
            disabled={!validation.overall}
            onPress={() =>
              if validation.overall {
                changeHandle({handle: Handles.createFullHandle(subdomain, host)})
              }}
          >
            {isPending
              ? <Ui.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
              : <Ui.ButtonText>{Lingui.trans(Lingui.msgTag`Save`)}</Ui.ButtonText>}
          </Ui.Button>
          <U.Text style={Style.Array([U.leadingSnug])}>
            {Lingui.transWithComponents(
              Lingui.msgTag`If you have your own domain, you can use that as your handle. This lets you self-verify your identity. <0>Learn more here.</0>`,
              dict{
                "0": <Ui.InlineLinkText
                  label={l(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
                  to="https://bsky.social/about/blog/4-28-2023-domain-handle-tutorial"
                  style={Style.Array([U.fontSemiBold])}
                  disableMismatchWarning=true
                />,
              },
            )}
          </U.Text>
          <Ui.Button
            label={l(Lingui.msgTag`I have my own domain`)}
            variant=#outline
            color=#primary
            size=#large
            onPress=goToOwnHandle
          >
            <Ui.ButtonText>{Lingui.trans(Lingui.msgTag`I have my own domain`)}</Ui.ButtonText>
            <Ui.ButtonIcon
              icon=SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded" position=#right
            />
          </Ui.Button>
        </Animation.LayoutTransitionView>
      </Bindings.NativeView>
    </Animation.LayoutConfig>
  })
}

module OwnHandlePage = {
  type props = {goToServiceHandle: unit => unit}

  let make = React.component(({goToServiceHandle}: props) => {
    let {translate: l} = Lingui.useLingui()
    let t = U.useTheme()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let currentDid = currentAccount->Option.map(account => account.did)
    let (dnsPanel, setDNSPanel) = Bindings.ReactState.useBoolState(true)
    let (domain, setDomain) = Bindings.ReactState.useStringState("")
    let {refreshSession} = AccountSecurityUi.useSessionApi()
    let control = ComposerSettingsUi.useDialogContext()
    let fetchDid = Ui.useFetchDid()
    let queryClient = Q.useQueryClient()
    let {mutate: changeHandle, isPending, error, isSuccess} = useChangeHandle(
      refreshSession,
      control,
      currentAccount,
      queryClient,
    )
    let verification: Q.keyedActionMutationResult<verifyReason> = Q.useKeyedActionMutation({
      mutationKey: ["verify-handle", domain],
      mutationFn: async () => {
        let did = await fetchDid(domain)
        if Some(did) != currentDid {
          Bindings.NativeControl.raiseReason(mismatchError(did))
        }
        true
      },
    })
    let {
      mutate: verify,
      isPending: isVerifyPending,
      isSuccess: isVerified,
      error: verifyError,
      reset: resetVerification,
    } = verification
    let cardStyle = () => Style.Array([
      Style.Object(t.atoms.bg_contrast_25),
      U.roundedSm,
      U.pMd,
      U.border,
      Style.Object(t.atoms.border_contrast_low),
    ])
    <Bindings.NativeView style={Style.Array([U.flex1, U.gapLg])}>
      {isSuccess
        ? <Animation.View entering=Animation.fadeIn exiting=Animation.fadeOut>
            <SuccessMessage text={l(Lingui.msgTag`Handle changed!`)} />
          </Animation.View>
        : Bindings.ReactElements.falseNode}
      {Bindings.JsValue.isTruthy(error)
        ? <Animation.View entering=Animation.fadeIn exiting=Animation.fadeOut>
            <ChangeHandleError error />
          </Animation.View>
        : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(error))}
      {Bindings.JsValue.isTruthy(verifyError)
        ? <Animation.View entering=Animation.fadeIn exiting=Animation.fadeOut>
            <Ui.Admonition kind=#error>
              {switch verifyError {
              | Mismatch(err) =>
                Lingui.trans(
                  Lingui.msgTag`Wrong DID returned from server. Received: ${Lingui.Text(
                    receivedDid(err),
                  )}`,
                )
              | _ => Lingui.trans(Lingui.msgTag`Failed to verify handle. Please try again.`)
              }}
            </Ui.Admonition>
          </Animation.View>
        : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(verifyError))}
      <Animation.LayoutTransitionView
        layout={U.nativeAnimation(Animation.linearTransition)}
        style={Style.Array([U.flex1, U.gapMd, U.overflowHidden])}
      >
        <Bindings.NativeView>
          <TextFieldUi.LabelText>
            {Lingui.trans(Lingui.msgTag`Enter the domain you want to use`)}
          </TextFieldUi.LabelText>
          <TextFieldUi.Root>
            <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
            <Ui.Input
              label={l(Lingui.msgTag`New handle`)}
              placeholder={l(Lingui.msgTag`e.g. alice.com`)}
              editable={!isPending}
              value=domain
              onChangeText={text => {
                setDomain(text)
                resetVerification()
              }}
              autoCapitalize=#none
              autoCorrect=false
            />
          </TextFieldUi.Root>
        </Bindings.NativeView>
        <Ui.Segmented.Root
          label={l(Lingui.msgTag`Choose domain verification method`)}
          kind=#tabs
          value={dnsPanel ? #dns : #file}
          onChange={values => setDNSPanel(values == #dns)}
        >
          <Ui.Segmented.Item value=#dns label={l(Lingui.msgTag`DNS Panel`)}>
            <Ui.Segmented.ItemText>{Lingui.trans(Lingui.msgTag`DNS Panel`)}</Ui.Segmented.ItemText>
          </Ui.Segmented.Item>
          <Ui.Segmented.Item value=#file label={l(Lingui.msgTag`No DNS Panel`)}>
            <Ui.Segmented.ItemText>
              {Lingui.trans(Lingui.msgTag`No DNS Panel`)}
            </Ui.Segmented.ItemText>
          </Ui.Segmented.Item>
        </Ui.Segmented.Root>
        {dnsPanel
          ? <>
              <U.Text>
                {Lingui.trans(Lingui.msgTag`Add the following DNS record to your domain:`)}
              </U.Text>
              <Bindings.NativeView style={cardStyle()}>
                <U.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
                  {Lingui.trans(Lingui.msgTag`Host:`)}
                </U.Text>
                <Bindings.NativeView style={Style.Array([U.pyXs])}>
                  <Ui.CopyButton
                    color=#secondary
                    value="_atproto"
                    label={l(Lingui.msgTag`Copy host`)}
                    style={Style.Array([U.bgTransparent])}
                    hoverStyle={Style.Array([U.bgTransparent])}
                    hitSlop=Ui.hitSlop10
                  >
                    <U.Text style={Style.Array([U.textMd, U.flex1])}>
                      {React.string("_atproto")}
                    </U.Text>
                    <Ui.ButtonIcon
                      icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                    />
                  </Ui.CopyButton>
                </Bindings.NativeView>
                <U.Text style={Style.Array([U.mtXs, Style.Object(t.atoms.text_contrast_medium)])}>
                  {Lingui.trans(Lingui.msgTag`Type:`)}
                </U.Text>
                <Bindings.NativeView style={Style.Array([U.pyXs])}>
                  <U.Text style={Style.Array([U.textMd])}>{React.string("TXT")}</U.Text>
                </Bindings.NativeView>
                <U.Text style={Style.Array([U.mtXs, Style.Object(t.atoms.text_contrast_medium)])}>
                  {Lingui.trans(Lingui.msgTag`Value:`)}
                </U.Text>
                <Bindings.NativeView style={Style.Array([U.pyXs])}>
                  <Ui.CopyButton
                    color=#secondary
                    value={"did=" ++ currentDid->Option.getOr("undefined")}
                    label={l(Lingui.msgTag`Copy TXT record value`)}
                    style={Style.Array([U.bgTransparent])}
                    hoverStyle={Style.Array([U.bgTransparent])}
                    hitSlop=Ui.hitSlop10
                  >
                    <U.Text style={Style.Array([U.textMd, U.flex1])}>
                      {React.string("did=")}
                      {currentDid->Option.map(React.string)->Option.getOr(React.null)}
                    </U.Text>
                    <Ui.ButtonIcon
                      icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                    />
                  </Ui.CopyButton>
                </Bindings.NativeView>
              </Bindings.NativeView>
              <U.Text>{Lingui.trans(Lingui.msgTag`This should create a domain record at:`)}</U.Text>
              <Bindings.NativeView style={cardStyle()}>
                <U.Text style={Style.Array([U.textMd])}>
                  {React.string("_atproto.")}
                  {React.string(domain)}
                </U.Text>
              </Bindings.NativeView>
            </>
          : <>
              <U.Text>{Lingui.trans(Lingui.msgTag`Upload a text file to:`)}</U.Text>
              <Bindings.NativeView style={cardStyle()}>
                <U.Text style={Style.Array([U.textMd])}>
                  {React.string("https://")}
                  {React.string(domain)}
                  {React.string("/.well-known/atproto-did")}
                </U.Text>
              </Bindings.NativeView>
              <U.Text>{Lingui.trans(Lingui.msgTag`That contains the following:`)}</U.Text>
              <Ui.CopyButton
                value={currentDid->Option.getOr("")}
                label={l(Lingui.msgTag`Copy DID`)}
                size=#large
                shape=#rectangular
                color=#secondary
                style={Style.Array([
                  U.pxMd,
                  U.border,
                  Style.Object(t.atoms.border_contrast_low),
                  Style.Object(t.atoms.bg_contrast_25),
                ])}
              >
                <U.Text style={Style.Array([U.textMd, U.flex1])}>
                  {currentDid->Option.map(React.string)->Option.getOr(React.null)}
                </U.Text>
                <Ui.ButtonIcon
                  icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                />
              </Ui.CopyButton>
            </>}
      </Animation.LayoutTransitionView>
      {isVerified
        ? <Animation.NativeAnimatedLayoutView
            entering=Animation.fadeIn
            exiting=Animation.fadeOut
            layout={U.nativeAnimation(Animation.linearTransition)}
          >
            <SuccessMessage text={l(Lingui.msgTag`Domain verified!`)} />
          </Animation.NativeAnimatedLayoutView>
        : Bindings.ReactElements.falseNode}
      <Animation.LayoutTransitionView layout={U.nativeAnimation(Animation.linearTransition)}>
        {switch currentAccount->Option.flatMap(Ui.accountHandle) {
        | Some(handle) if String.endsWith(handle, ".bsky.social") =>
          <Ui.Admonition kind=#info style={Style.Array([U.mbMd])}>
            {Lingui.transWithComponents(
              Lingui.msgTag`Your current handle <0>${Lingui.Text(
                Handles.sanitizeHandle(handle, Some("@"), None),
              )}</0> will automatically remain reserved for you. You can switch back to it at any time from this account.`,
              dict{"0": <Ui.TextPlaceholder style={Style.Array([U.fontSemiBold])} />},
            )}
          </Ui.Admonition>
        | Some(_) => Bindings.ReactElements.falseNode
        | None => React.null
        }}
        <Ui.Button
          label={isVerified
            ? l(Lingui.msgTag`Update to ${Lingui.Text(domain)}`)
            : dnsPanel
            ? l(Lingui.msgTag`Verify DNS Record`)
            : l(Lingui.msgTag`Verify Text File`)}
          variant=#solid
          size=#large
          color=#primary
          disabled={String.trim(domain) == ""}
          onPress={() =>
            if isVerified {
              changeHandle({handle: domain})
            } else {
              verify()
            }}
        >
          {isPending || isVerifyPending
            ? <Ui.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
            : <Ui.ButtonText>
                {isVerified
                  ? Lingui.trans(Lingui.msgTag`Update to ${Lingui.Text(domain)}`)
                  : dnsPanel
                  ? Lingui.trans(Lingui.msgTag`Verify DNS Record`)
                  : Lingui.trans(Lingui.msgTag`Verify Text File`)}
              </Ui.ButtonText>}
        </Ui.Button>
        <Ui.Button
          label={l(Lingui.msgTag`Use default provider`)}
          accessibilityHint={l(Lingui.msgTag`Returns to previous page`)}
          onPress=goToServiceHandle
          variant=#outline
          color=#secondary
          size=#large
          style={Style.Array([U.mtSm])}
        >
          <Ui.ButtonIcon icon=SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded" position=#left />
          <Ui.ButtonText>
            {Lingui.trans(Lingui.msgTag`Nevermind, create a handle for me`)}
          </Ui.ButtonText>
        </Ui.Button>
      </Animation.LayoutTransitionView>
    </Bindings.NativeView>
  })
}

module Inner = {
  type props = {}

  let make = React.component((_props: props) => {
    let control = ComposerSettingsUi.useDialogContext()
    let {translate: l} = Lingui.useLingui()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let {data: serviceInfo, error: serviceInfoError, refetch} = Ui.useServiceQuery(
      currentAccount->Option.flatMap(Ui.accountService)->Option.getOr(""),
    )
    let (page, setPage) = Bindings.ReactState.useStringState("provided-handle")
    let cancelButton = React.useCallback2(() =>
      <Ui.Button
        label={l(Lingui.msgTag`Cancel`)}
        onPress={() => BadgeUi.close(control)}
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([U.roundedFull])}
      >
        <Ui.ButtonText style={Style.Array([U.textMd])}>
          {Lingui.trans(Lingui.msgTag`Cancel`)}
        </Ui.ButtonText>
      </Ui.Button>
    , (control, l))
    <Ui.ScrollableInner
      label={l(Lingui.msgTag`Change Handle`)}
      header={<Ui.Header renderLeft=cancelButton>
        <Ui.HeaderText>{Lingui.trans(Lingui.msgTag`Change Handle`)}</Ui.HeaderText>
      </Ui.Header>}
      contentContainerStyle={Style.Array([U.pt0, U.px0])}
    >
      <Bindings.NativeView style={Style.Array([U.flex1, U.ptLg, U.pxXl])}>
        {Bindings.JsValue.isTruthy(serviceInfoError)
          ? <Ui.ErrorScreen
              title={l(Lingui.msgTag`Oops!`)}
              message={l(Lingui.msgTag`There was an issue fetching your service info`)}
              details={SettingsUtilityUi.cleanError(serviceInfoError)}
              onPressTryAgain=refetch
            />
          : switch serviceInfo {
            | Nullable.Value(serviceInfo) if Bindings.JsValue.isTruthy(serviceInfo) =>
              <Animation.LayoutConfig skipEntering=true skipExiting=true>
                {page == "provided-handle"
                  ? <Animation.OptionalTransitionView
                      key=page
                      entering={U.nativeAnimation(Animation.slideInLeft)}
                      exiting={U.nativeAnimation(Animation.slideOutLeft)}
                    >
                      <ProvidedHandlePage serviceInfo goToOwnHandle={() => setPage("own-handle")} />
                    </Animation.OptionalTransitionView>
                  : <Animation.OptionalTransitionView
                      key=page
                      entering={U.nativeAnimation(Animation.slideInRight)}
                      exiting={U.nativeAnimation(Animation.slideOutRight)}
                    >
                      <OwnHandlePage goToServiceHandle={() => setPage("provided-handle")} />
                    </Animation.OptionalTransitionView>}
              </Animation.LayoutConfig>
            | _ =>
              <Bindings.NativeView
                style={Style.Array([U.flex1, U.justifyCenter, U.alignCenter, U.py4xl])}
              >
                <SettingsActivityUi.Loader size=#xl />
              </Bindings.NativeView>
            }}
      </Bindings.NativeView>
    </Ui.ScrollableInner>
  })
}

let \"ChangeHandleDialog" = React.component(({control}: props) =>
  <AppPasswordUi.Outer control nativeOptions={{fullHeight: true}}>
    <Inner />
  </AppPasswordUi.Outer>
)

let make = \"ChangeHandleDialog"
