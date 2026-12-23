module T = ComposerDraftTypes
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Picker = Bindings.ExpoImagePicker
module View = Bindings.NativeView
module Input = ComposerTextInputUi
module Ref = ComposerAutocompleteUi

type textRef = React.ref<Nullable.t<Input.api>>

type props = {
  post: T.post,
  dispatch: T.action => unit,
  textInputRef: Null.t<textRef>,
  topicsEnabled: bool,
  topicDisabled: bool,
  isActive: bool,
  isReply: bool,
  isFirstPost: bool,
  isLastPost: bool,
  isPartOfThread: bool,
  canRemovePost: bool,
  canRemoveQuote: bool,
  onClearVideo: string => unit,
  onSelectVideo: (string, Picker.asset) => unknown,
  onError: string => unit,
  onPublish: Bindings.RichText.t => unit,
  pollQuestionErrorKey?: float,
  onPollErrorShown?: View.node => unit,
}

type atoms = {
  mx_lg: Style.t,
  mb_sm: Style.t,
  mb_lg: Style.t,
  flex_grow: Style.t,
  flex_row: Style.t,
  flex_1: Style.t,
  mt_xs: Style.t,
  pt_xs: Style.t,
  absolute: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/lib/constants") external supportedMimes: array<string> = "SUPPORTED_MIME_TYPES"
@module("#/lib/constants") external \"MAX_GRAPHEME_LENGTH": float = "MAX_GRAPHEME_LENGTH"

@get external requiredAccount: BadgeUi.session => BadgeUi.account = "currentAccount"
@get @return(nullable) external currentTopic: T.post => option<T.topic> = "topic"

@module("#/lib/media/video/util") external mimeToExt: string => string = "mimeToExt"
@module("#/state/gallery") external pasteImage: string => promise<T.image> = "pasteImage"

@module("./videos/metadata")
external getVideoMetadata: Bindings.ExpoFileSystem.browserFile => promise<Picker.asset> =
  "getVideoMetadata"

type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

@module("#/lib/merge-refs")
external mergeRefs: array<Ref.reactRef<Input.api>> => Ref.reactRef<Input.api> = "mergeRefs"

let styles = values => Style.Array(values)

let localStyles = Bindings.NativeApi.StyleSheet.create({
  "inactivePost": Style.Object(dict{"opacity": V.toUnknown(0.5)}),
})

module UserAvatar = {
  type props = {
    avatar: Nullable.t<string>,
    size: float,
    @as("type") kind: [#labeler | #user],
    style: Style.t,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module Topic = {
  let make = TopicButton.\"TopicButton"
}

module Button = {
  type props = {
    label: string,
    size: [#small],
    color: [#secondary],
    variant: [#ghost],
    shape: [#round],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module PollEditor = {
  type props = {
    poll: PollState.pollDraft,
    hasQuestion: bool,
    questionErrorKey: float,
    onErrorShown?: View.node => unit,
    onAddOption: unit => unit,
    onRemoveOption: string => unit,
    onChangeOption: (string, string) => unit,
    onReorderOptions: array<string> => unit,
    onChangeEnd: PollState.pollEnd => unit,
    onChangeTheme: PollThemes.theme => unit,
    onRemove: unit => unit,
    onFocus: unit => unit,
  }

  @module("#/features/polls/PollEditor") external make: React.component<props> = "PollEditor"
}

module Embeds = {
  let make = ComposerAttachments.\"ComposerEmbeds"
}

module Prompt = DraftUi.Prompt.Basic
module ButtonIcon = ComposerSettingsUi.ButtonIcon

let \"ComposerPost" = (
  {
    post,
    dispatch,
    textInputRef,
    topicsEnabled,
    topicDisabled,
    isActive,
    isReply,
    isFirstPost,
    isLastPost,
    isPartOfThread,
    canRemovePost,
    canRemoveQuote,
    onClearVideo,
    onSelectVideo,
    onError,
    onPublish,
    ?pollQuestionErrorKey,
    ?onPollErrorShown,
  }: props,
) => {
  let pollQuestionErrorKey = pollQuestionErrorKey->Option.getOr(0.)
  let currentDid = (BadgeUi.useSession()->requiredAccount).did
  let inputRef = React.useRef(Nullable.null)
  let l = Lingui.useLingui().translate
  let {data: currentProfile} = PostUi.useProfileQuery({did: currentDid})
  let richtext = post.richtext
  let isTextOnly =
    !V.isTruthy(post.embed.link) &&
    !V.isTruthy(post.embed.quote) &&
    !V.isTruthy(post.embed.media) &&
    !V.isTruthy(post.poll)
  let forceMinHeight = isWeb && isTextOnly && isActive
  let placeholder = if V.isTruthy(post.poll) {
    l(
      Lingui.msg({
        message: "Ask a question…",
        comment: "Post composer placeholder when a poll is attached",
      }),
    )
  } else if isReply {
    if isFirstPost {
      l(Lingui.msg({message: "Write your reply"}))
    } else {
      l(Lingui.msg({message: "Add another post"}))
    }
  } else {
    l(Lingui.msg({message: "What's up?"}))
  }
  let discardPromptControl = DraftUi.usePromptControl()
  let dispatchPost = React.useCallback2(
    action => dispatch(T.UpdatePost({postId: post.id, postAction: action})),
    (dispatch, post.id),
  )
  let postImagesCount = switch post.embed.media {
  | Nullable.Value(media) if T.mediaKind(media) == "images" || T.mediaKind(media) == "gallery" =>
    media->T.mediaImages->Array.length->Int.toFloat
  | _ => 0.
  }
  let onImageAdd = ComposerMediaActions.useAddImagesWithCap(postImagesCount, dispatchPost)
  let onNewLink = React.useCallback1(uri => dispatchPost(T.EmbedAddUri({uri: uri})), [dispatchPost])
  let onPhotoPasted = React.useCallback4(async uri => {
    if (
      uri->String.startsWith("data:video/") || (isWeb && uri->String.startsWith("data:image/gif"))
    ) {
      if !isNative {
        let mimeType = uri->String.slice(~start=5)->String.split(";")->Array.getUnsafe(0)
        if supportedMimes->Array.includes(mimeType) {
          let name = `pasted.${mimeToExt(mimeType)}`
          let file = await Bindings.Fetch.fetchUrl(uri)
          ->Promise.then(res => res->Bindings.Fetch.blob)
          ->Bindings.BrowserMedia.thenFile(blob =>
            Bindings.BrowserMedia.fileFromBlobs([blob], name, {mime: mimeType})
          )
          onSelectVideo(post.id, await getVideoMetadata(file))->ignore
        } else {
          toast(l(Lingui.msgTag`Unsupported video type: ${Lingui.Text(mimeType)}`), {kind: #error})
        }
      }
    } else {
      let res = await pasteImage(uri)
      onImageAdd([res])->ignore
    }
  }, (post.id, onSelectVideo, onImageAdd, l))
  ComposerLifecycle.useHideKeyboardOnBackground()
  let a = atoms
  <View.Collapsable
    collapsable=false
    style={styles([
      a.mx_lg,
      a.mb_sm,
      !isActive && isLastPost ? a.mb_lg : Style.False,
      !isActive ? localStyles["inactivePost"] : Style.False,
      isTextOnly && isLastPost && isNative ? a.flex_grow : Style.False,
    ])}
  >
    <View style={styles([a.flex_row, isNative ? a.flex_1 : Style.False])}>
      <UserAvatar
        avatar={switch currentProfile {
        | Nullable.Value(profile) => Profile.avatar(profile)
        | _ => Nullable.undefined
        }}
        size=42.
        kind={switch currentProfile {
        | Nullable.Value(profile) =>
          switch Profile.associated(profile) {
          | Some(associated) if V.isTruthy(associated.labeler) => #labeler
          | _ => #user
          }
        | _ => #user
        }}
        style={styles([a.mt_xs])}
      />
      <TextInput
        ref={mergeRefs([
          Ref.Object(inputRef),
          switch textInputRef {
          | Null.Value(value) => Ref.Object(value)
          | Null.Null => Ref.Null
          },
        ])}
        header={if topicsEnabled && !isReply {
          <Topic
            did=currentDid
            value=?{post->currentTopic->Option.map(topic => topic.value)}
            disabled=topicDisabled
            onSelect={value => {
              dispatchPost(
                T.UpdateTopic({
                  topic: switch value {
                  | Some(value) if V.isTruthy(value) => Some({value: value})
                  | _ => None
                  },
                }),
              )
              switch inputRef.current {
              | Nullable.Value(input) => input.focus()
              | _ => ()
              }
            }}
          />
        } else {
          React.null
        }}
        style={styles([a.pt_xs])}
        richtext
        placeholder
        autoFocus=isActive
        webForceMinHeight=forceMinHeight
        hasRightPadding=isPartOfThread
        isActive
        setRichText={rt => dispatchPost(T.UpdateRichtext({richtext: rt}))}
        onFocus={() => dispatch(T.FocusPost({postId: post.id}))}
        onPhotoPasted={uri => onPhotoPasted(uri)->ignore}
        onNewLink
        onError
        onPressPublish=onPublish
        accessible=true
        accessibilityLabel={l(Lingui.msg({message: "Write post"}))}
        accessibilityHint={l(
          Lingui.msg({
            message: Lingui.macroTemplate`Compose posts up to ${Lingui.Text(
              Lingui.pluralOtherText(
                V.isTruthy(\"MAX_GRAPHEME_LENGTH") ? \"MAX_GRAPHEME_LENGTH" : 0.,
                {other: "# characters"},
              ),
            )} in length`,
          }),
        )}
      />
    </View>
    {if canRemovePost && isActive {
      <>
        <Button
          label={l(Lingui.msg({message: "Delete post"}))}
          size=#small
          color=#secondary
          variant=#ghost
          shape=#round
          style={styles([
            a.absolute,
            Style.Object(dict{"top": V.toUnknown(0.), "right": V.toUnknown(0.)}),
          ])}
          onPress={() => {
            if (
              post.shortenedGraphemeLength > 0 ||
              topicsEnabled && V.isTruthy(post.topic) ||
              V.isTruthy(post.embed.media) ||
              V.isTruthy(post.embed.link) ||
              V.isTruthy(post.embed.quote) ||
              V.isTruthy(post.poll)
            ) {
              discardPromptControl->BadgeUi.openDialog
            } else {
              dispatch(T.RemovePost({postId: post.id}))
            }
          }}
        >
          <ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
        </Button>
        <Prompt
          control=discardPromptControl
          title={l(Lingui.msg({message: "Discard post?"}))}
          description={l(Lingui.msg({message: "Are you sure you'd like to discard this post?"}))}
          onConfirm={() => dispatch(T.RemovePost({postId: post.id}))}
          confirmButtonCta={l(Lingui.msg({message: "Discard"}))}
          confirmButtonColor=#negative
        />
      </>
    } else {
      React.null
    }}
    <Embeds
      canRemoveQuote
      embed=post.embed
      dispatch=dispatchPost
      clearVideo={() => onClearVideo(post.id)}
      isActivePost=isActive
      hasPoll={V.isTruthy(post.poll)}
    />
    {switch post.poll {
    | Some(poll) if V.isTruthy(poll) =>
      <PollEditor
        poll
        hasQuestion={PollState.hasVisibleText(richtext->Bindings.RichText.text)}
        questionErrorKey=pollQuestionErrorKey
        onErrorShown=?onPollErrorShown
        onAddOption={() => dispatchPost(T.PollAddOption({}))}
        onRemoveOption={optionId => dispatchPost(T.PollRemoveOption({optionId: optionId}))}
        onChangeOption={(optionId, text) => dispatchPost(T.PollUpdateOption({optionId, text}))}
        onReorderOptions={optionIds => dispatchPost(T.PollReorderOptions({optionIds: optionIds}))}
        onChangeEnd={end => dispatchPost(T.PollSetEnd({end: end}))}
        onChangeTheme={theme => dispatchPost(T.PollSetTheme({theme: theme}))}
        onRemove={() => dispatchPost(T.PollRemove({}))}
        onFocus={() => dispatch(T.FocusPost({postId: post.id}))}
      />
    | _ => React.null
    }}
  </View.Collapsable>
}

let \"ComposerPost" = React.memo(React.component(\"ComposerPost"))
