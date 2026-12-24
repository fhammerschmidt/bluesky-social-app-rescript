module Style = Bindings.NativeStyle

type initialValues = {name?: string, description?: string, avatar: Nullable.t<string>}
type createMutation
type updateMutation
type mutation<'a> = {mutateAsync: 'a, error: Nullable.t<unknown>, isError: bool, isPending: bool}

@module("#/state/queries/list")
external useListCreateMutation: unit => mutation<createMutation> = "useListCreateMutation"

@module("#/state/queries/list")
external useListMetadataMutation: unit => mutation<updateMutation> = "useListMetadataMutation"

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

type messages = {updatedMessage: string, createdMessage: string}

type saveArgs = {
  list: option<RescriptAtproto.Graph.listView>,
  activePurpose: string,
  displayName: string,
  descriptionRt: Bindings.RichText.t,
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

@module("./listEditorNativeActions")
external saveList: saveArgs => promise<unit> = "saveList"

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
