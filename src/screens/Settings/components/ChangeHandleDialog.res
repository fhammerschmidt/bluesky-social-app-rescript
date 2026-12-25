module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Animation = Bindings.Reanimated
module Query = Bindings.ReactQuery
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
  HandleQueries.useUpdateHandleMutation(
    Nullable.make({
      HandleQueries.onSuccess: _ => {
        account->Option.forEach(account =>
          Query.invalidateQueries(
            queryClient,
            {queryKey: ChangeHandleUi.profileKey(account.did)},
          )->ignore
        )
        refreshSession()->Bindings.JsPromise.thenDo(_ => BadgeUi.close(control))->ignore
      },
    }),
  )

module SuccessMessage = {
  type props = {text: string}

  let make = React.component(({text}: props) => {
    let {gtMobile} = VerificationUi.useBreakpoints()
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.gapMd,
        RescriptUi.flexRow,
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
        gtMobile ? RescriptUi.pxMd : RescriptUi.pxSm,
        RescriptUi.pyXs,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([
          Style.Object(
            dict{"height": Bindings.JsValue.toUnknown(20), "width": Bindings.JsValue.toUnknown(20)},
          ),
          RescriptUi.roundedFull,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          Style.Object(
            dict{"backgroundColor": Bindings.JsValue.toUnknown(RescriptUi.positive500(t.palette))},
          ),
        ])}
      >
        <ChangeHandleUi.Check fill={RescriptUi.white(t.palette)} size=#xs />
      </Bindings.NativeView>
      <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
        {React.string(text)}
      </RescriptUi.Text>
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
    <ChangeHandleUi.Admonition kind=#error>{React.string(message)}</ChangeHandleUi.Admonition>
  })
}

module ProvidedHandlePage = {
  type props = {serviceInfo: Service.describeServer, goToOwnHandle: unit => unit}

  let make = React.component(({serviceInfo, goToOwnHandle}: props) => {
    let {translate: l} = Lingui.useLingui()
    let (subdomain, setSubdomain) = Bindings.ReactState.useStringState("")
    let {refreshSession} = AccountSecurityUi.useSessionApi()
    let control = ComposerSettingsUi.useDialogContext()
    let account = BadgeUi.useSession()->BadgeUi.currentAccount
    let queryClient = Query.useQueryClient()
    let profile = ChangeHandleUi.useCurrentAccountProfile()
    let verification = VerificationState.useSimpleVerificationState({profile: ?profile})
    let mutation = useChangeHandle(refreshSession, control, account, queryClient)
    let {mutate: changeHandle, isPending, isSuccess} = mutation
    let error = Query.mutationRawReason(mutation)
    let host = serviceInfo.availableUserDomains->Array.getUnsafe(0)
    let validation = React.useMemo2(
      () => Handles.validateServiceHandle(subdomain, host),
      (subdomain, host),
    )
    let isInvalid =
      !validation.handleChars || !validation.hyphenStartOrEnd || !validation.totalLength
    <Animation.LayoutConfig skipEntering=true>
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapMd])}>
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
          layout={RescriptUi.nativeAnimation(Animation.linearTransition)}
          style={Style.Array([RescriptUi.flex1, RescriptUi.gapMd])}
        >
          {verification.isVerified && verification.role == #default
            ? <ChangeHandleUi.Admonition kind=#error>
                {Lingui.transWithComponents(
                  Lingui.msg({
                    message: "You are verified. You will lose your verification status if you change your handle. <0>Learn more.</0>",
                  }),
                  dict{
                    "0": <ChangeHandleUi.InlineLinkText
                      label={l(
                        Lingui.msg({message: "Learn more", context: "english-only-resource"}),
                      )}
                      to=ChangeHandleUi.verificationAnnouncement
                    />,
                  },
                )}
              </ChangeHandleUi.Admonition>
            : Bindings.ReactElements.falseNode}
          <Bindings.NativeView>
            <TextFieldUi.LabelText>{Lingui.trans(Lingui.msgTag`New handle`)}</TextFieldUi.LabelText>
            <TextFieldUi.Root isInvalid>
              <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
              <ChangeHandleUi.Input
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
          <RescriptUi.Text>
            {Lingui.transWithComponents(
              Lingui.msgTag`Your full handle will be <0>@${Lingui.Text(
                Handles.createFullHandle(subdomain, host),
              )}</0>`,
              dict{
                "0": <ChangeHandleUi.TextPlaceholder
                  style={Style.Array([RescriptUi.fontSemiBold])}
                />,
              },
            )}
          </RescriptUi.Text>
          <ChangeHandleUi.Button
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
              ? <ChangeHandleUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
              : <ChangeHandleUi.ButtonText>
                  {Lingui.trans(Lingui.msgTag`Save`)}
                </ChangeHandleUi.ButtonText>}
          </ChangeHandleUi.Button>
          <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
            {Lingui.transWithComponents(
              Lingui.msgTag`If you have your own domain, you can use that as your handle. This lets you self-verify your identity. <0>Learn more here.</0>`,
              dict{
                "0": <ChangeHandleUi.InlineLinkText
                  label={l(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
                  to="https://bsky.social/about/blog/4-28-2023-domain-handle-tutorial"
                  style={Style.Array([RescriptUi.fontSemiBold])}
                  disableMismatchWarning=true
                />,
              },
            )}
          </RescriptUi.Text>
          <ChangeHandleUi.Button
            label={l(Lingui.msgTag`I have my own domain`)}
            variant=#outline
            color=#primary
            size=#large
            onPress=goToOwnHandle
          >
            <ChangeHandleUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`I have my own domain`)}
            </ChangeHandleUi.ButtonText>
            <ChangeHandleUi.ButtonIcon
              icon=SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded" position=#right
            />
          </ChangeHandleUi.Button>
        </Animation.LayoutTransitionView>
      </Bindings.NativeView>
    </Animation.LayoutConfig>
  })
}

module OwnHandlePage = {
  type props = {goToServiceHandle: unit => unit}

  let make = React.component(({goToServiceHandle}: props) => {
    let {translate: l} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let currentDid = currentAccount->Option.map(account => account.did)
    let (dnsPanel, setDNSPanel) = Bindings.ReactState.useBoolState(true)
    let (domain, setDomain) = Bindings.ReactState.useStringState("")
    let {refreshSession} = AccountSecurityUi.useSessionApi()
    let control = ComposerSettingsUi.useDialogContext()
    let fetchDid = HandleQueries.useFetchDid()
    let queryClient = Query.useQueryClient()
    let mutation = useChangeHandle(refreshSession, control, currentAccount, queryClient)
    let {mutate: changeHandle, isPending, isSuccess} = mutation
    let error = Query.mutationRawReason(mutation)
    let verification: Query.keyedActionMutationResult<verifyReason> = Query.useKeyedActionMutation({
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
      RescriptUi.roundedSm,
      RescriptUi.pMd,
      RescriptUi.border,
      Style.Object(t.atoms.border_contrast_low),
    ])
    <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapLg])}>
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
            <ChangeHandleUi.Admonition kind=#error>
              {switch verifyError {
              | Mismatch(err) =>
                Lingui.trans(
                  Lingui.msgTag`Wrong DID returned from server. Received: ${Lingui.Text(
                    receivedDid(err),
                  )}`,
                )
              | _ => Lingui.trans(Lingui.msgTag`Failed to verify handle. Please try again.`)
              }}
            </ChangeHandleUi.Admonition>
          </Animation.View>
        : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(verifyError))}
      <Animation.LayoutTransitionView
        layout={RescriptUi.nativeAnimation(Animation.linearTransition)}
        style={Style.Array([RescriptUi.flex1, RescriptUi.gapMd, RescriptUi.overflowHidden])}
      >
        <Bindings.NativeView>
          <TextFieldUi.LabelText>
            {Lingui.trans(Lingui.msgTag`Enter the domain you want to use`)}
          </TextFieldUi.LabelText>
          <TextFieldUi.Root>
            <TextFieldUi.Icon icon=SvgIconAt.\"At_Stroke2_Corner0_Rounded" />
            <ChangeHandleUi.Input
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
        <ChangeHandleUi.Segmented.Root
          label={l(Lingui.msgTag`Choose domain verification method`)}
          kind=#tabs
          value={dnsPanel ? #dns : #file}
          onChange={values => setDNSPanel(values == #dns)}
        >
          <ChangeHandleUi.Segmented.Item value=#dns label={l(Lingui.msgTag`DNS Panel`)}>
            <ChangeHandleUi.Segmented.ItemText>
              {Lingui.trans(Lingui.msgTag`DNS Panel`)}
            </ChangeHandleUi.Segmented.ItemText>
          </ChangeHandleUi.Segmented.Item>
          <ChangeHandleUi.Segmented.Item value=#file label={l(Lingui.msgTag`No DNS Panel`)}>
            <ChangeHandleUi.Segmented.ItemText>
              {Lingui.trans(Lingui.msgTag`No DNS Panel`)}
            </ChangeHandleUi.Segmented.ItemText>
          </ChangeHandleUi.Segmented.Item>
        </ChangeHandleUi.Segmented.Root>
        {dnsPanel
          ? <>
              <RescriptUi.Text>
                {Lingui.trans(Lingui.msgTag`Add the following DNS record to your domain:`)}
              </RescriptUi.Text>
              <Bindings.NativeView style={cardStyle()}>
                <RescriptUi.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
                  {Lingui.trans(Lingui.msgTag`Host:`)}
                </RescriptUi.Text>
                <Bindings.NativeView style={Style.Array([RescriptUi.pyXs])}>
                  <ChangeHandleUi.CopyButton
                    color=#secondary
                    value="_atproto"
                    label={l(Lingui.msgTag`Copy host`)}
                    style={Style.Array([RescriptUi.bgTransparent])}
                    hoverStyle={Style.Array([RescriptUi.bgTransparent])}
                    hitSlop=ChangeHandleUi.hitSlop10
                  >
                    <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.flex1])}>
                      {React.string("_atproto")}
                    </RescriptUi.Text>
                    <ChangeHandleUi.ButtonIcon
                      icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                    />
                  </ChangeHandleUi.CopyButton>
                </Bindings.NativeView>
                <RescriptUi.Text
                  style={Style.Array([RescriptUi.mtXs, Style.Object(t.atoms.text_contrast_medium)])}
                >
                  {Lingui.trans(Lingui.msgTag`Type:`)}
                </RescriptUi.Text>
                <Bindings.NativeView style={Style.Array([RescriptUi.pyXs])}>
                  <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
                    {React.string("TXT")}
                  </RescriptUi.Text>
                </Bindings.NativeView>
                <RescriptUi.Text
                  style={Style.Array([RescriptUi.mtXs, Style.Object(t.atoms.text_contrast_medium)])}
                >
                  {Lingui.trans(Lingui.msgTag`Value:`)}
                </RescriptUi.Text>
                <Bindings.NativeView style={Style.Array([RescriptUi.pyXs])}>
                  <ChangeHandleUi.CopyButton
                    color=#secondary
                    value={"did=" ++ currentDid->Option.getOr("undefined")}
                    label={l(Lingui.msgTag`Copy TXT record value`)}
                    style={Style.Array([RescriptUi.bgTransparent])}
                    hoverStyle={Style.Array([RescriptUi.bgTransparent])}
                    hitSlop=ChangeHandleUi.hitSlop10
                  >
                    <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.flex1])}>
                      {React.string("did=")}
                      {currentDid->Option.map(React.string)->Option.getOr(React.null)}
                    </RescriptUi.Text>
                    <ChangeHandleUi.ButtonIcon
                      icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                    />
                  </ChangeHandleUi.CopyButton>
                </Bindings.NativeView>
              </Bindings.NativeView>
              <RescriptUi.Text>
                {Lingui.trans(Lingui.msgTag`This should create a domain record at:`)}
              </RescriptUi.Text>
              <Bindings.NativeView style={cardStyle()}>
                <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
                  {React.string("_atproto.")}
                  {React.string(domain)}
                </RescriptUi.Text>
              </Bindings.NativeView>
            </>
          : <>
              <RescriptUi.Text>
                {Lingui.trans(Lingui.msgTag`Upload a text file to:`)}
              </RescriptUi.Text>
              <Bindings.NativeView style={cardStyle()}>
                <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
                  {React.string("https://")}
                  {React.string(domain)}
                  {React.string("/.well-known/atproto-did")}
                </RescriptUi.Text>
              </Bindings.NativeView>
              <RescriptUi.Text>
                {Lingui.trans(Lingui.msgTag`That contains the following:`)}
              </RescriptUi.Text>
              <ChangeHandleUi.CopyButton
                value={currentDid->Option.getOr("")}
                label={l(Lingui.msgTag`Copy DID`)}
                size=#large
                shape=#rectangular
                color=#secondary
                style={Style.Array([
                  RescriptUi.pxMd,
                  RescriptUi.border,
                  Style.Object(t.atoms.border_contrast_low),
                  Style.Object(t.atoms.bg_contrast_25),
                ])}
              >
                <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.flex1])}>
                  {currentDid->Option.map(React.string)->Option.getOr(React.null)}
                </RescriptUi.Text>
                <ChangeHandleUi.ButtonIcon
                  icon=SvgIconSquareBehindSquare4.\"SquareBehindSquare4_Stroke2_Corner0_Rounded"
                />
              </ChangeHandleUi.CopyButton>
            </>}
      </Animation.LayoutTransitionView>
      {isVerified
        ? <Animation.NativeAnimatedLayoutView
            entering=Animation.fadeIn
            exiting=Animation.fadeOut
            layout={RescriptUi.nativeAnimation(Animation.linearTransition)}
          >
            <SuccessMessage text={l(Lingui.msgTag`Domain verified!`)} />
          </Animation.NativeAnimatedLayoutView>
        : Bindings.ReactElements.falseNode}
      <Animation.LayoutTransitionView
        layout={RescriptUi.nativeAnimation(Animation.linearTransition)}
      >
        {switch currentAccount->Option.flatMap(ChangeHandleUi.accountHandle) {
        | Some(handle) if String.endsWith(handle, ".bsky.social") =>
          <ChangeHandleUi.Admonition kind=#info style={Style.Array([RescriptUi.mbMd])}>
            {Lingui.transWithComponents(
              Lingui.msgTag`Your current handle <0>${Lingui.Text(
                Handles.sanitizeHandle(handle, Some("@"), None),
              )}</0> will automatically remain reserved for you. You can switch back to it at any time from this account.`,
              dict{
                "0": <ChangeHandleUi.TextPlaceholder
                  style={Style.Array([RescriptUi.fontSemiBold])}
                />,
              },
            )}
          </ChangeHandleUi.Admonition>
        | Some(_) => Bindings.ReactElements.falseNode
        | None => React.null
        }}
        <ChangeHandleUi.Button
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
            ? <ChangeHandleUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon />
            : <ChangeHandleUi.ButtonText>
                {isVerified
                  ? Lingui.trans(Lingui.msgTag`Update to ${Lingui.Text(domain)}`)
                  : dnsPanel
                  ? Lingui.trans(Lingui.msgTag`Verify DNS Record`)
                  : Lingui.trans(Lingui.msgTag`Verify Text File`)}
              </ChangeHandleUi.ButtonText>}
        </ChangeHandleUi.Button>
        <ChangeHandleUi.Button
          label={l(Lingui.msgTag`Use default provider`)}
          accessibilityHint={l(Lingui.msgTag`Returns to previous page`)}
          onPress=goToServiceHandle
          variant=#outline
          color=#secondary
          size=#large
          style={Style.Array([RescriptUi.mtSm])}
        >
          <ChangeHandleUi.ButtonIcon
            icon=SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded" position=#left
          />
          <ChangeHandleUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Nevermind, create a handle for me`)}
          </ChangeHandleUi.ButtonText>
        </ChangeHandleUi.Button>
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
    let serviceQuery = Service.useServiceQuery(
      currentAccount->Option.flatMap(ChangeHandleUi.accountService)->Option.getOr(""),
    )
    let serviceInfo = Query.fullNullableData(serviceQuery)
    let serviceInfoError = Query.fullRawError(serviceQuery)
    let refetch = Query.fullRefetch(serviceQuery)
    let (page, setPage) = Bindings.ReactState.useStringState("provided-handle")
    let cancelButton = React.useCallback2(() =>
      <ChangeHandleUi.Button
        label={l(Lingui.msgTag`Cancel`)}
        onPress={() => BadgeUi.close(control)}
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([RescriptUi.roundedFull])}
      >
        <ChangeHandleUi.ButtonText style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(Lingui.msgTag`Cancel`)}
        </ChangeHandleUi.ButtonText>
      </ChangeHandleUi.Button>
    , (control, l))
    <ChangeHandleUi.ScrollableInner
      label={l(Lingui.msgTag`Change Handle`)}
      header={<ChangeHandleUi.Header renderLeft=cancelButton>
        <ChangeHandleUi.HeaderText>
          {Lingui.trans(Lingui.msgTag`Change Handle`)}
        </ChangeHandleUi.HeaderText>
      </ChangeHandleUi.Header>}
      contentContainerStyle={Style.Array([RescriptUi.pt0, RescriptUi.px0])}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flex1, RescriptUi.ptLg, RescriptUi.pxXl])}
      >
        {Bindings.JsValue.isTruthy(serviceInfoError)
          ? <ChangeHandleUi.ErrorScreen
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
                      entering={RescriptUi.nativeAnimation(Animation.slideInLeft)}
                      exiting={RescriptUi.nativeAnimation(Animation.slideOutLeft)}
                    >
                      <ProvidedHandlePage serviceInfo goToOwnHandle={() => setPage("own-handle")} />
                    </Animation.OptionalTransitionView>
                  : <Animation.OptionalTransitionView
                      key=page
                      entering={RescriptUi.nativeAnimation(Animation.slideInRight)}
                      exiting={RescriptUi.nativeAnimation(Animation.slideOutRight)}
                    >
                      <OwnHandlePage goToServiceHandle={() => setPage("provided-handle")} />
                    </Animation.OptionalTransitionView>}
              </Animation.LayoutConfig>
            | _ =>
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.justifyCenter,
                  RescriptUi.alignCenter,
                  RescriptUi.py4xl,
                ])}
              >
                <SettingsActivityUi.Loader size=#xl />
              </Bindings.NativeView>
            }}
      </Bindings.NativeView>
    </ChangeHandleUi.ScrollableInner>
  })
}

let \"ChangeHandleDialog" = React.component(({control}: props) =>
  <AppPasswordUi.Outer control nativeOptions={{fullHeight: true}}>
    <Inner />
  </AppPasswordUi.Outer>
)

let make = \"ChangeHandleDialog"
