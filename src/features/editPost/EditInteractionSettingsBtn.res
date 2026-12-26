module PostView = RescriptAtproto.PostView

type props = {post: PostView.t, record: PostPresentationUi.postRecord}
@get external rawPost: props => PostView.t = "post"
@get external rawRecord: props => PostPresentationUi.postRecord = "record"

type threadgateQueryInput = {
  postUri: string,
  initialData: Nullable.t<PostPresentationUi.threadgateView>,
}

type threadgateQuery = {data: Nullable.t<PostPresentationUi.threadgateView>}

@module("#/state/queries/threadgate")
external useThreadgateViewQuery: threadgateQueryInput => threadgateQuery = "useThreadgateViewQuery"

type embeddingRule
type postgate = {embeddingRules: Nullable.t<array<embeddingRule>>}
type postgateQuery = {data: Nullable.t<postgate>}

@module("#/state/queries/postgate")
external usePostgateQuery: {"postUri": string} => postgateQuery = "usePostgateQuery"

@module("#/state/queries/threadgate/util")
external threadgateViewToAllowUISetting: Nullable.t<PostPresentationUi.threadgateView> => array<
  ComposerDraftTypes.allowSetting,
> = "threadgateViewToAllowUISetting"

@module("#/env") external isNative: bool = "IS_NATIVE"

module InteractionDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    postUri: string,
    rootPostUri: string,
    initialThreadgateView: Nullable.t<PostPresentationUi.threadgateView>,
  }

  @module("#/components/dialogs/PostInteractionSettingsDialog")
  external make: React.component<props> = "PostInteractionSettingsDialog"
}

let rootPostUri = (record: PostPresentationUi.postRecord, post) => {
  let uri = switch record.reply {
  | Nullable.Value(reply) =>
    switch reply.root {
    | Nullable.Value(root) => Nullable.make(root.uri)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  JsValue.isTruthy(uri) ? Nullable.getUnsafe(uri) : PostView.uri(post)
}

let \"EditInteractionSettingsBtn" = React.component(@directive("'use memo'") (props: props) => {
  let post = rawPost(props)
  let record = rawRecord(props)
  let {translate} = Lingui.useLingui()
  let control = BadgeUi.useDialogControl()
  let rootUri = rootPostUri(record, post)
  let {data: threadgateView} = useThreadgateViewQuery({
    postUri: rootUri,
    initialData: PostPresentationUi.threadgate(post),
  })
  let {data: postgate} = usePostgateQuery({"postUri": PostView.uri(post)})
  let allow = threadgateViewToAllowUISetting(
    switch threadgateView {
    | Nullable.Value(_) => threadgateView
    | _ => Nullable.undefined
    },
  )
  let anyoneCanReply =
    JsArray.rawLength(allow) == 1.0 && Array.getUnsafe(allow, 0).kind == #everybody
  let anyoneCanQuote = switch postgate {
  | Nullable.Value(postgate) =>
    switch postgate.embeddingRules {
    | Nullable.Value(rules) => !JsValue.isTruthy(JsArray.rawLength(rules))
    | _ => true
    }
  | _ => true
  }
  let anyoneCanInteract = anyoneCanReply && anyoneCanQuote
  let label = anyoneCanInteract
    ? translate(Lingui.msg({message: "Anyone can interact"}))
    : translate(Lingui.msg({message: "Interaction limited"}))
  let onPress = () => {
    if isNative && NativeApi.Keyboard.isVisible() {
      NativeApi.Keyboard.dismiss()
    }
    BadgeUi.openDialog(control)
  }
  <>
    <ComposerSettingsUi.Button
      color=#secondary
      size=#small
      testID="editPostInteractionSettingsBtn"
      onPress
      label
      accessibilityHint={translate(
        Lingui.msg({message: "Opens a dialog to choose who can interact with this post"}),
      )}
    >
      <ComposerSettingsUi.ButtonIcon
        icon={anyoneCanInteract
          ? SvgIconGlobe.\"Earth_Stroke2_Corner0_Rounded"
          : SvgIconGroup.\"Group3_Stroke2_Corner0_Rounded"}
      />
      <ComposerSettingsUi.ButtonText numberOfLines=1.0 maxFontSizeMultiplier=2.0>
        {React.string(label)}
      </ComposerSettingsUi.ButtonText>
      <ComposerSettingsUi.ButtonIcon
        icon={SvgIconChevron.\"TinyChevronBottom_Stroke2_Corner0_Rounded"} size=#"2xs"
      />
    </ComposerSettingsUi.Button>
    <InteractionDialog
      control
      postUri={PostView.uri(post)}
      rootPostUri=rootUri
      initialThreadgateView={PostPresentationUi.threadgate(post)}
    />
  </>
})

let make = \"EditInteractionSettingsBtn"
