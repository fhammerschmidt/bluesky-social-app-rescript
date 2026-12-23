module U = ComposerSettingsUi
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type allowSetting = {
  @as("type") kind: [#everybody | #nobody | #mention | #following | #followers | #list],
}

type postgate = dict<unknown>
type rules = array<dict<unknown>>
@get external embeddingRules: postgate => Nullable.t<rules> = "embeddingRules"

type props = {
  postgate: postgate,
  onChangePostgate: postgate => unit,
  threadgateAllowUISettings: array<allowSetting>,
  onChangeThreadgateAllowUISettings: array<allowSetting> => unit,
  hasPoll?: bool,
  style?: Style.t,
}

@module("#/storage/hooks/threadgate-nudged")
external useThreadgateNudged: unit => (bool, bool => unit) = "useThreadgateNudged"

@module("react") external useBoolState: bool => (bool, bool => unit) = "useState"
@module("#/env") external isNative: bool = "IS_NATIVE"

type interactionSettings = {
  threadgateAllowRules: option<rules>,
  postgateEmbeddingRules: Nullable.t<rules>,
}

type preferences = {postInteractionSettings: interactionSettings}

@get
external getInteraction: preferences => Nullable.t<interactionSettings> = "postInteractionSettings"

type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

type threadgateRecord = {
  @as("$type") kind: string,
  post: string,
  createdAt: string,
  allow: option<rules>,
}

@module("@atproto/syntax") external toDatetimeString: Date.t => string = "toDatetimeString"

@module("#/state/queries/threadgate")
external recordToSettings: threadgateRecord => Nullable.t<array<allowSetting>> =
  "threadgateRecordToAllowUISetting"

@module("#/state/queries/threadgate")
external settingsToRecord: array<allowSetting> => option<rules> =
  "threadgateAllowUISettingToAllowRecordValue"

type postgateInput = {post: string, embeddingRules: rules}

@module("#/state/queries/postgate/util")
external createPostgateRecord: postgateInput => Nullable.t<postgate> = "createPostgateRecord"

@module("fast-deep-equal") external deepEqual: (unknown, unknown) => bool = "default"
type mutationInput = {threadgateAllowRules: option<rules>, postgateEmbeddingRules: rules}
type mutationOptions = {onError: unknown => unit, onSettled: unit => unit}
type mutation = {mutate: mutationInput => unit, isPending: bool}

@module("#/state/queries/post-interaction-settings")
external useMutation: mutationOptions => mutation = "usePostInteractionSettingsMutation"

@module("#/lib/strings/errors") external isNetworkError: unknown => bool = "isNetworkError"
type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, {"safeMessage": unknown}) => unit = "error"

module TooltipOuter = {
  type props = {
    modal: bool,
    visible: bool,
    onVisibleChange: bool => unit,
    position: [#top],
    children: React.element,
  }

  @module("#/components/Tooltip") external make: React.component<props> = "Outer"
}

module TooltipTarget = {
  type props = {children: React.element}
  @module("#/components/Tooltip") external make: React.component<props> = "Target"
}

module TooltipBubble = {
  type props = {label: string, children: React.element}
  @module("#/components/Tooltip") external make: React.component<props> = "BubbleText"
}

module InteractionDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    onSave: unit => unit,
    isSaving: bool,
    postgate: postgate,
    onChangePostgate: postgate => unit,
    threadgateAllowUISettings: array<allowSetting>,
    onChangeThreadgateAllowUISettings: array<allowSetting> => unit,
    hasPoll: bool,
    isDirty: bool,
    persist: bool,
    onChangePersist: bool => unit,
  }

  @module("#/components/dialogs/PostInteractionSettingsDialog")
  external make: React.component<props> = "PostInteractionSettingsControlledDialog"
}

let \"ThreadgateBtn" = (
  {
    postgate,
    onChangePostgate,
    threadgateAllowUISettings,
    onChangeThreadgateAllowUISettings,
    ?hasPoll,
  }: props,
) => {
  let l = Lingui.useLingui().translate
  let hasPoll = hasPoll->Option.getOr(false)
  let ax = PostUi.useAnalytics()
  let control = BadgeUi.useDialogControl()
  let (threadgateNudged, setThreadgateNudged) = useThreadgateNudged()
  let (showTooltip, setShowTooltip) = useBoolState(false)
  let (tooltipWasShown, _) = useBoolState(!threadgateNudged)
  React.useEffect1(() => {
    if !threadgateNudged {
      let timeout = Bindings.Timer.setTimeout(() => setShowTooltip(true), 1000.)
      Some(() => Bindings.Timer.clearTimeout(timeout))
    } else {
      None
    }
  }, [threadgateNudged])
  let onDismissTooltip = visible => {
    if !visible {
      setThreadgateNudged(true)
      setShowTooltip(false)
    }
  }
  let {data: preferences} = usePreferencesQuery()
  let (persist, setPersist) = useBoolState(false)
  let onPress = () => {
    ax->PostUi.metric("composer:threadgate:open", dict{"nudged": V.toUnknown(tooltipWasShown)})
    if isNative && Bindings.NativeApi.Keyboard.isVisible() {
      Bindings.NativeApi.Keyboard.dismiss()
    }
    setShowTooltip(false)
    setThreadgateNudged(true)
    control->BadgeUi.openDialog
  }
  let prefThreadgate = recordToSettings({
    kind: "app.bsky.feed.threadgate",
    post: "",
    createdAt: toDatetimeString(Date.make()),
    allow: switch preferences {
    | Nullable.Value(prefs) => prefs.postInteractionSettings.threadgateAllowRules
    | _ => None
    },
  })
  let prefPostgate = createPostgateRecord({
    post: "",
    embeddingRules: switch preferences
    ->Nullable.toOption
    ->Option.flatMap(p => p->getInteraction->Nullable.toOption)
    ->Option.flatMap(s => s.postgateEmbeddingRules->Nullable.toOption) {
    | Some(rules) if V.isTruthy(rules) => rules
    | _ => []
    },
  })
  let isDirty = React.useMemo4(() => {
    let everybody = [{kind: #everybody}]
    !deepEqual(
      V.toUnknown(threadgateAllowUISettings),
      V.toUnknown(prefThreadgate->Nullable.toOption->Option.getOr(everybody)),
    ) ||
    !deepEqual(
      V.toUnknown(postgate->embeddingRules),
      V.toUnknown(
        prefPostgate
        ->Nullable.toOption
        ->Option.flatMap(p => p->embeddingRules->Nullable.toOption)
        ->Option.getOr([]),
      ),
    )
  }, (prefThreadgate, prefPostgate, threadgateAllowUISettings, postgate))
  let {mutate: persistChanges, isPending: isSaving} = useMutation({
    onError: err => {
      if !isNetworkError(err) {
        logger->logError("Failed to persist threadgate settings", {"safeMessage": err})
      }
    },
    onSettled: () => control->BadgeUi.closeThen(() => setPersist(false)),
  })
  let anyoneCanReply =
    threadgateAllowUISettings->Array.length == 1 &&
      (threadgateAllowUISettings->Array.getUnsafe(0)).kind == #everybody
  let anyoneCanQuote = switch postgate->embeddingRules {
  | Nullable.Value(rules) if V.isTruthy(rules) => rules->Array.length == 0
  | _ => true
  }
  let anyoneCanInteract = anyoneCanReply && anyoneCanQuote
  let label = anyoneCanInteract
    ? l(Lingui.msg({message: "Anyone can interact"}))
    : l(Lingui.msg({message: "Interaction limited"}))
  <>
    <TooltipOuter modal=false visible=showTooltip onVisibleChange=onDismissTooltip position=#top>
      <TooltipTarget>
        <U.Button
          color={showTooltip ? #primary_subtle : #secondary}
          size=#small
          testID="openReplyGateButton"
          onPress
          label
          accessibilityHint={l(
            Lingui.msg({message: "Opens a dialog to choose who can interact with this post"}),
          )}
        >
          <U.ButtonIcon
            icon={anyoneCanInteract
              ? SvgIconGlobe.\"Earth_Stroke2_Corner0_Rounded"
              : SvgIconGroup.\"Group3_Stroke2_Corner0_Rounded"}
          />
          <U.ButtonText numberOfLines=1. maxFontSizeMultiplier=2.>
            {React.string(label)}
          </U.ButtonText>
          <U.ButtonIcon
            icon={SvgIconChevron.\"TinyChevronBottom_Stroke2_Corner0_Rounded"} size=#"2xs"
          />
        </U.Button>
      </TooltipTarget>
      <TooltipBubble
        label={l(Lingui.msg({message: "Psst! You can edit who can interact with this post."}))}
      >
        {Lingui.trans(Lingui.msg({message: "Psst! You can edit who can interact with this post."}))}
      </TooltipBubble>
    </TooltipOuter>
    <InteractionDialog
      control
      onSave={() => {
        if persist {
          persistChanges({
            threadgateAllowRules: settingsToRecord(threadgateAllowUISettings),
            postgateEmbeddingRules: postgate->embeddingRules->Nullable.toOption->Option.getOr([]),
          })
        } else {
          control->BadgeUi.close
        }
      }}
      isSaving
      postgate
      onChangePostgate
      threadgateAllowUISettings
      onChangeThreadgateAllowUISettings
      hasPoll
      isDirty
      persist
      onChangePersist=setPersist
    />
  </>
}

let \"ThreadgateBtn" = React.component(\"ThreadgateBtn")
