module U = DraftUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module V = Bindings.JsValue
type saveResult = {success: bool}

type props = {
  onSelectDraft: DraftTypes.summary => unit,
  onSaveDraft: unit => promise<saveResult>,
  onDiscard: unit => unit,
  isEmpty: bool,
  isDirty: bool,
  isEditingDraft: bool,
  isSaving: bool,
  canSaveDraft: bool,
  hasPoll: bool,
  textLength: float,
}

let \"DraftsButton" = (
  {
    onSelectDraft,
    onSaveDraft,
    onDiscard,
    isEmpty,
    isDirty,
    isEditingDraft,
    isSaving,
    canSaveDraft,
    hasPoll,
    textLength,
  }: props,
) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let draftsDialogControl = BadgeUi.useDialogControl()
  let savePromptControl = U.usePromptControl()
  let handlePress = () =>
    if isEmpty || !isDirty {
      draftsDialogControl->BadgeUi.openDialog
    } else {
      savePromptControl->BadgeUi.openDialog
    }
  let handleSaveAndOpen = async () => {
    let {success} = await onSaveDraft()
    if success {
      draftsDialogControl->BadgeUi.openDialog
    }
  }
  let handleDiscardAndOpen = () => {
    ax->PostUi.metric(
      "draft:discard",
      dict{
        "logContext": V.toUnknown("BeforeDraftsList"),
        "hadContent": V.toUnknown(!isEmpty),
        "textLength": V.toUnknown(textLength),
      },
    )
    onDiscard()
    draftsDialogControl->BadgeUi.openDialog
  }
  <>
    <U.Button
      label={isSaving
        ? l(Lingui.msg({message: "Saving draft…"}))
        : l(Lingui.msg({message: "Drafts"}))}
      variant=#ghost
      color=#primary
      shape=#default
      size=#small
      style={Style.Array([Ui.pySm, Ui.pxMd, U.mxXs])}
      disabled=isSaving
      onPress=handlePress
    >
      <U.ButtonText style={Style.Array([Ui.textMd])} maxFontSizeMultiplier=2.>
        {isSaving
          ? Lingui.trans(Lingui.msg({message: "Saving draft…"}))
          : Lingui.trans(Lingui.msg({message: "Drafts"}))}
      </U.ButtonText>
    </U.Button>
    <DraftsListDialog control=draftsDialogControl onSelectDraft />
    <U.Prompt.Outer control=savePromptControl>
      <U.Prompt.Content>
        <U.Prompt.Title>
          {canSaveDraft
            ? (
                isEditingDraft
                  ? Lingui.trans(Lingui.msg({message: "Save changes?"}))
                  : Lingui.trans(Lingui.msg({message: "Save draft?"}))
              )
            : Lingui.trans(Lingui.msg({message: "Discard draft?"}))}
        </U.Prompt.Title>
      </U.Prompt.Content>
      <U.Prompt.Description>
        {canSaveDraft
          ? (
              isEditingDraft
                ? Lingui.trans(
                    Lingui.msg({
                      message: "You have unsaved changes. Would you like to save them before viewing your drafts?",
                    }),
                  )
                : Lingui.trans(
                    Lingui.msg({
                      message: "Would you like to save this as a draft before viewing your drafts?",
                    }),
                  )
            )
          : Lingui.trans(
              Lingui.msg({
                message: "You can only save drafts up to 1000 characters. Would you like to discard this post before viewing your drafts?",
              }),
            )}
        {canSaveDraft && hasPoll
          ? <>
              {React.string(" ")}
              {Lingui.trans(Lingui.msg({message: "Polls aren’t saved in drafts."}))}
            </>
          : React.null}
      </U.Prompt.Description>
      <U.Prompt.Actions>
        {canSaveDraft
          ? <U.Prompt.Action
              cta={isEditingDraft
                ? l(Lingui.msg({message: "Save changes"}))
                : l(Lingui.msg({message: "Save draft"}))}
              onPress={() => handleSaveAndOpen()->ignore}
              color=#primary
            />
          : React.null}
        <U.Prompt.Cancel cta={l(Lingui.msg({message: "Keep editing"}))} />
        <U.Prompt.Action
          cta={l(Lingui.msg({message: "Discard"}))}
          onPress=handleDiscardAndOpen
          color=#negative_subtle
        />
      </U.Prompt.Actions>
    </U.Prompt.Outer>
  </>
}

let \"DraftsButton" = React.component(\"DraftsButton")
let make = \"DraftsButton"
