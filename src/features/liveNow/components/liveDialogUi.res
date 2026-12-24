module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type statusView = {record: unknown, expiresAt: Nullable.t<string>}
type embedView = {@as("external") externalData: {uri: string}}
type config = {currentAccountAllowedHosts: Set.t<string>}
@module("#/features/liveNow") external useLiveNowConfig: unit => config = "useLiveNowConfig"

@module("#/features/liveNow")
external useActorStatus: Bindings.ProfileModeration.view => statusView = "useActorStatus"

@module("#/state/shell") external useTickEveryMinute: unit => float = "useTickEveryMinute"

@module("#/lib/hooks/useDebouncedValue")
external useDebouncedUrl: (Null.t<string>, float) => Null.t<string> = "useDebouncedValue"

type metaQuery = {
  data: option<LinkPreview.linkMeta>,
  isSuccess: bool,
  isLoading: bool,
  error: Nullable.t<unknown>,
}

@module("#/features/liveNow")
external useLiveLinkMetaQuery: Null.t<string> => metaQuery = "useLiveLinkMetaQuery"

type mutation = {mutate: unit => unit, isPending: bool, error: Nullable.t<unknown>}

@module("#/features/liveNow")
external upsertLiveStatus: (float, option<LinkPreview.linkMeta>) => mutation =
  "useUpsertLiveStatusMutation"

@module("#/features/liveNow")
external editLiveStatus: (float, option<LinkPreview.linkMeta>, option<string>) => mutation =
  "useUpsertLiveStatusMutation"

@module("#/features/liveNow")
external useRemoveLiveStatusMutation: unit => mutation = "useRemoveLiveStatusMutation"

type timeFormat = {hour: [#numeric], minute: [#"2-digit"]}

@module("#/lib/strings/time")
external formatDateTime: (Lingui.i18n, Date.t, timeFormat) => string = "formatDateTime"

let formatTime = (i18n, date) => formatDateTime(i18n, date, {hour: #numeric, minute: #"2-digit"})

type size = [#large | #small]
type color = [#primary | #secondary | #negative_subtle]
type variant = [#solid | #ghost]
type platformSize = {native: size, web: size}
type platformVariant = {native: variant, web: variant}
@module("#/alf") external platformSize: platformSize => size = "platform"
@module("#/alf") external platformVariant: platformVariant => variant = "platform"

module Button = {
  type props = {
    label: string,
    size: size,
    color: color,
    variant: variant,
    onPress: unit => unit,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Admonition = {
  type props = {@as("type") kind: [#error | #tip], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Label = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "LabelText"
}

module FieldRoot = {
  type props = {isInvalid: bool, children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Input = {
  type props = {
    label: string,
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    returnKeyType: [#done],
    autoCapitalize: [#none],
    autoComplete: [#url],
    autoCorrect: bool,
    onSubmitEditing?: unit => unit,
  }

  @module("#/components/forms/TextField") external make: React.component<props> = "Input"
}

// Omit the optional submit prop on Go Live, rather than forwarding an own
// undefined prop through TextField.Input.
@obj
external inputProps: (
  ~label: string,
  ~placeholder: string,
  ~value: string,
  ~onChangeText: string => unit,
  ~onFocus: unit => unit,
  ~onBlur: unit => unit,
  ~returnKeyType: [#done],
  ~autoCapitalize: [#none],
  ~autoComplete: [#url],
  ~autoCorrect: bool,
  ~onSubmitEditing: unit => unit=?,
  unit,
) => Input.props = ""

module ProfileHeader = {
  type props = {children: React.element}
  @module("#/components/ProfileCard") external make: React.component<props> = "Header"
}

module ProfileAvatar = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    moderationOpts: Bindings.ProfileModeration.options,
    liveOverride: bool,
    disabledPreview: bool,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module ProfileNameAndHandle = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    moderationOpts: Bindings.ProfileModeration.options,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "NameAndHandle"
}

module Select = {
  module Root = {
    type props = {value: string, onValueChange: string => unit, children: React.element}
    @module("#/components/Select") external make: React.component<props> = "Root"
  }

  module Trigger = {
    type props = {label: string, children: React.element}
    @module("#/components/Select") external make: React.component<props> = "Trigger"
  }

  module Content = {
    type props = {
      renderItem: (float, float, string) => React.element,
      items: array<float>,
      valueExtractor: float => string,
    }

    @module("#/components/Select") external make: React.component<props> = "Content"
  }
}

let isInvalid = (liveLinkError, linkMetaError) =>
  liveLinkError != "" || Bindings.JsValue.isTruthy(linkMetaError)

let linkError = (liveLinkError, linkMetaError) =>
  <Admonition kind=#error>
    {liveLinkError != ""
      ? Lingui.trans(Lingui.msgTag`This is not a valid link`)
      : React.string(SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(linkMetaError)))}
  </Admonition>

let linkInput = (l, liveLink, setLiveLink, setLiveLinkError, isSourceInvalid, onSubmitEditing) =>
  <Bindings.NativeView>
    <Label>{Lingui.trans(Lingui.msgTag`Live link`)}</Label>
    <FieldRoot isInvalid=isSourceInvalid>
      {React.jsx(
        Input.make,
        inputProps(
          ~label=l(Lingui.msgTag`Live link`),
          ~placeholder=l(Lingui.msgTag`www.mylivestream.tv`),
          ~value=liveLink,
          ~onChangeText=setLiveLink,
          ~onFocus=() => setLiveLinkError(""),
          ~onBlur=() => {
            if !Bindings.JsValue.isTruthy(UrlHelpers.definitelyUrl(liveLink)) {
              setLiveLinkError("Invalid URL")
            }
          },
          ~returnKeyType=#done,
          ~autoCapitalize=#none,
          ~autoComplete=#url,
          ~autoCorrect=false,
          ~onSubmitEditing?,
          (),
        ),
      )}
    </FieldRoot>
  </Bindings.NativeView>

let errorBanner = error =>
  Bindings.JsValue.isTruthy(error)
    ? <Admonition kind=#error>
        {React.string(SettingsUtilityUi.cleanError(Bindings.JsValue.toUnknown(error)))}
      </Admonition>
    : React.null

let actionLayout = () =>
  RescriptUi.platform({
    native: Style.Array([RescriptUi.gapMd, RescriptUi.ptLg]),
    web: Style.Array([RescriptUi.flexRowReverse, RescriptUi.gapMd, RescriptUi.alignCenter]),
  })

let buttonSize = () => platformSize({native: #large, web: #small})

type appealStatus = {uri: Nullable.t<string>, cid: Nullable.t<string>}
type proxyClient = RescriptAtproto.Client.t

@module("#/state/session")
external useFirstPartyProxyClient: unit => proxyClient = "useFirstPartyProxyClient"

@get external clientDid: proxyClient => Nullable.t<string> = "did"
@val external dev: bool = "__DEV__"
@module("#/lib/constants") external modProxyService: string = "MOD_PROXY_SERVICE"

type appealSubject = {@as("$type") tag: [#"com.atproto.repo.strongRef"], uri: string, cid: string}
type appealParams = {subject: appealSubject, reason: string}

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appealMethod: RescriptAtproto.Client.method<appealParams, unknown> =
  "appealActionedSubject"

@module("#/logger") @scope("logger")
external logAppeal: (string, {details: string}) => unit = "info"

module AppealButton = {
  type props = {
    testID: string,
    variant: [#solid],
    color: [#primary],
    size: [#large],
    onPress: unit => unit,
    label: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
