module Style = NativeStyle

type initialValues = {name?: string, description?: string, avatar: Nullable.t<string>}
type createMutation = ListQueries.createParams => promise<RescriptAtproto.Client.writeRef>
type updateMutation = ListQueries.metadataParams => promise<RescriptAtproto.Client.writeRef>

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

type messages = {updatedMessage: string, createdMessage: string}

type saveArgs = {
  list: option<RescriptAtproto.Graph.listView>,
  activePurpose: string,
  displayName: string,
  descriptionRt: SdkRichText.t,
  newListAvatar: SelectDialogImage.image,
  appviewClient: RescriptAtproto.Client.t,
  createListMutation: createMutation,
  updateListMutation: updateMutation,
  control: BadgeUi.dialogControl,
  onSave: option<string => unit>,
  setImageError: string => unit,
  setDisplayNameTooShort: bool => unit,
  messages: unit => messages,
}

let logSaveError = reason =>
  Logger.logger.error(
    LoggerTypes.Text("Failed to create/edit list"),
    Some(dict{"message": JsValue.toUnknown(JsValue.toString(reason))}),
  )

let saveList = (
  {
    list,
    activePurpose,
    displayName,
    descriptionRt,
    newListAvatar,
    appviewClient,
    createListMutation,
    updateListMutation,
    control,
    onSave,
    setImageError,
    setDisplayNameTooShort,
    messages,
  }: saveArgs,
) => {
  // The original native transaction evaluates translated messages before its
  // catch and keeps its RichText instance across detectFacets.
  let translated = ref(None)
  let detected = ref(None)
  NativeControl.createConditionalAwaitChainGuard(
    () => {
      setImageError("")
      setDisplayNameTooShort(false)
      translated := Some(messages())
      if displayName === "" {
        NativeControl.tryCatchSync(() => setDisplayNameTooShort(true), logSaveError)
        false
      } else {
        true
      }
    },
    () => {
      let richText = SdkRichText.makeTextWithOptions(
        {text: descriptionRt->SdkRichText.text->String.trimEnd},
        {cleanNewlines: true},
      )
      detected := Some(richText)
      richText->SdkRichText.detectFacets(appviewClient)
    },
    (_, _) => {
      let richText =
        detected.contents
        ->Option.getOrThrow
        ->RichTextManip.shortenLinks
        ->RichTextManip.stripInvalidMentions
      let {updatedMessage, createdMessage} = translated.contents->Option.getOrThrow
      let avatar = (newListAvatar :> Nullable.t<ListQueries.imageMeta>)
      switch list {
      | Some(list) =>
        Some({
          pending: updateListMutation({
            uri: list->RescriptAtproto.Graph.listUri,
            name: displayName,
            description: richText->SdkRichText.text,
            descriptionFacets: richText->SdkRichText.facets,
            avatar,
          }),
          finish: _ => {
            ProfileListMenuUi.showToast(updatedMessage)
            control->BadgeUi.closeThen(() =>
              onSave->Option.forEach(callback => callback(list->RescriptAtproto.Graph.listUri))
            )
          },
        })
      | None =>
        Some({
          pending: createListMutation({
            purpose: activePurpose,
            name: displayName,
            description: richText->SdkRichText.text,
            descriptionFacets: richText->SdkRichText.facets,
            avatar,
          }),
          finish: result => {
            let uri = RescriptAtproto.AtUri.uriStringToString(result.RescriptAtproto.Client.uri)
            ProfileListMenuUi.showToast(createdMessage)
            control->BadgeUi.closeThen(() => onSave->Option.forEach(callback => callback(uri)))
          },
        })
      }
    },
    () => (),
    logSaveError,
  )()
}

module Outer = {
  type nativeOptions = {preventDismiss: bool, fullHeight: bool}

  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: nativeOptions,
    testID: string,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module ScrollableInner = {
  type props = {
    label: string,
    style: Style.t,
    contentContainerStyle: Style.t,
    header: React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module EditableAvatar = {
  type props = {
    size: float,
    avatar: Nullable.t<string>,
    onSelectNewAvatar: Null.t<MediaImageTypes.imageMeta> => unit,
    @as("type") kind: [#list],
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "EditableUserAvatar"
}
