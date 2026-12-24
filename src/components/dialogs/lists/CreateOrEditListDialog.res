module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Graph = RescriptAtproto.Graph
module RichText = Bindings.RichText

let \"DISPLAY_NAME_MAX_GRAPHEMES" = 64.0
let \"DESCRIPTION_MAX_GRAPHEMES" = 300.0
let curatePurpose = "app.bsky.graph.defs#curatelist"

let truthyString = value => value->Option.filter(Bindings.JsValue.isTruthy)

let initialString = (existing, initial) =>
  truthyString(existing)->Option.orElse(truthyString(initial))->Option.getOr("")

let nameWarning = \"DISPLAY_NAME_MAX_GRAPHEMES" =>
  Lingui.trans(
    Lingui.msg({
      message: `List name is too long. ${Lingui.pluralOtherText(
          \"DISPLAY_NAME_MAX_GRAPHEMES",
          {other: "The maximum number of characters is #."},
        )}`,
    }),
  )

let descriptionWarning = \"DESCRIPTION_MAX_GRAPHEMES" =>
  Lingui.trans(
    Lingui.msg({
      message: `List description is too long. ${Lingui.pluralOtherText(
          \"DESCRIPTION_MAX_GRAPHEMES",
          {other: "The maximum number of characters is #."},
        )}`,
    }),
  )

module DialogInner = {
  @react.component
  let make = (
    ~list: option<Graph.listView>,
    ~purpose: option<string>,
    ~onSave: option<string => unit>,
    ~setDirty: bool => unit,
    ~onPressCancel: unit => unit,
    ~initialValues: option<CreateOrEditListUi.initialValues>,
  ) => {
    let list = list->Nullable.fromOption->Nullable.toOption
    let initialValues = initialValues->Nullable.fromOption->Nullable.toOption
    let activePurpose = React.useMemo2(() =>
      truthyString(list->Option.map(Graph.listPurpose))
      ->Option.orElse(truthyString(purpose))
      ->Option.getOr(curatePurpose)
    , (list, purpose))
    let isCurateList = activePurpose == curatePurpose
    let l = Lingui.useLingui().translate
    let t = RescriptUi.useTheme()
    // Facet/mention resolution belongs to appview, including logged-out fallback.
    let appviewClient = CreateOrEditListUi.useAppviewClient()
    let control = AfterReportUi.useDialogContext()
    let {
      mutateAsync: createListMutation,
      error: createListError,
      isError: isCreateListError,
      isPending: isCreatingList,
    } = CreateOrEditListUi.useListCreateMutation()
    let {
      mutateAsync: updateListMutation,
      error: updateListError,
      isError: isUpdateListError,
      isPending: isUpdatingList,
    } = CreateOrEditListUi.useListMetadataMutation()
    let (imageError, setImageError) = Bindings.ReactState.useStringState("")
    let (displayNameTooShort, setDisplayNameTooShort) = Bindings.ReactState.useBoolState(false)
    let initialDisplayName = initialString(
      list->Option.map(Graph.listName),
      initialValues->Option.flatMap(values => values.name),
    )
    let (displayName, setDisplayName) = Bindings.ReactState.useStringState(initialDisplayName)
    let listDescription =
      list->Option.flatMap(list => list->Graph.listDescription->Nullable.toOption)
    let inputDescription =
      initialValues
      ->Option.flatMap(values => values.description)
      ->Nullable.fromOption
      ->Nullable.toOption
    let initialDescription = initialString(listDescription, inputDescription)
    let (descriptionRt, setDescriptionRt) = RichText.useLazyState(() => {
      let text = listDescription->Option.orElse(inputDescription)->Option.getOr("")
      let facets = list->Option.flatMap(ProfileListMenuUi.descriptionFacets)
      switch facets {
      | Some(facets) if text != "" && Bindings.JsValue.isTruthy(facets) =>
        // Serialize the display form then redetect unresolved facets from a blank state.
        let serialized = RichTextHelpers.richTextToString(
          RichText.make({text, facets: Some(facets)}),
          false,
        )
        let richText = RichText.makeText({text: serialized})
        richText->RichText.detectFacetsWithoutResolution
        richText
      | _ => RichText.makeText({text: text})
      }
    })
    let initialAvatar = switch list->Option.flatMap(list =>
      list->Graph.listAvatar->Nullable.toOption
    ) {
    | Some(avatar) => Nullable.make(avatar)
    | None => initialValues->Option.map(values => values.avatar)->Option.getOr(Nullable.undefined)
    }
    let (listAvatar, setListAvatar) = Bindings.ReactState.useNullableStringState(initialAvatar)
    let (newListAvatar, setNewListAvatar) = SelectDialogImage.useImageState()
    let hasInitialValuesForCreate = list->Option.isNone && initialValues->Option.isSome
    let dirty =
      hasInitialValuesForCreate ||
      displayName !== initialDisplayName ||
      descriptionRt->RichText.text !== initialDescription ||
      listAvatar !== initialAvatar
    React.useEffect2(() => {
      setDirty(dirty)
      None
    }, (dirty, setDirty))
    let onSelectNewAvatar = React.useCallback3(
      img =>
        SelectDialogImage.selectImage(#avatar, img, setNewListAvatar, setListAvatar, setImageError),
      (setNewListAvatar, setListAvatar, setImageError),
    )
    let onPressSave = React.useCallback(() =>
      CreateOrEditListUi.saveList({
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
        messages: () => {
          updatedMessage: isCurateList
            ? l(Lingui.msg({message: "User list updated", context: "toast"}))
            : l(Lingui.msg({message: "Moderation list updated", context: "toast"})),
          createdMessage: isCurateList
            ? l(Lingui.msg({message: "User list created", context: "toast"}))
            : l(Lingui.msg({message: "Moderation list created", context: "toast"})),
        },
      })
    , (
      list,
      createListMutation,
      updateListMutation,
      onSave,
      control,
      displayName,
      descriptionRt,
      newListAvatar,
      setImageError,
      activePurpose,
      isCurateList,
      appviewClient,
      l,
    ))
    let displayNameTooLong = Helpers.isOverMaxGraphemeCount({
      text: Helpers.String(displayName),
      maxCount: \"DISPLAY_NAME_MAX_GRAPHEMES",
    })
    let descriptionTooLong =
      descriptionRt->RichTextManip.shortenLinks->RichText.graphemeLength->Int.toFloat >
        \"DESCRIPTION_MAX_GRAPHEMES"
    let cancelButton = React.useCallback2(() =>
      <ProfileEditFormUi.Button
        label={l(Lingui.msgTag`Cancel`)}
        onPress=onPressCancel
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([RescriptUi.roundedFull])}
        testID="editProfileCancelBtn"
      >
        <ProfileEditFormUi.ButtonText style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(Lingui.msgTag`Cancel`)}
        </ProfileEditFormUi.ButtonText>
      </ProfileEditFormUi.Button>
    , (onPressCancel, l))
    let saveButton = Bindings.ReactState.useCallback8(() =>
      <ProfileEditFormUi.SaveButton
        label={l(Lingui.msgTag`Save`)}
        onPress=onPressSave
        disabled={!dirty ||
        isCreatingList ||
        isUpdatingList ||
        displayNameTooLong ||
        descriptionTooLong}
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([RescriptUi.roundedFull])}
        testID="editProfileSaveBtn"
      >
        <ProfileEditFormUi.ButtonText
          style={Style.Array([
            RescriptUi.textMd,
            dirty ? Style.False : Style.Object(t.atoms->RescriptUi.textContrastLow),
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Save`)}
        </ProfileEditFormUi.ButtonText>
        {isCreatingList || isUpdatingList
          ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
          : Bindings.ReactElements.falseNode}
      </ProfileEditFormUi.SaveButton>
    , (
      l,
      t,
      dirty,
      onPressSave,
      isCreatingList,
      isUpdatingList,
      displayNameTooLong,
      descriptionTooLong,
    ))
    let onChangeDisplayName = React.useCallback1(text => {
      setDisplayName(text)
      if text != "" && displayNameTooShort {
        setDisplayNameTooShort(false)
      }
    }, [displayNameTooShort])
    let onChangeDescription = React.useCallback1(newText => {
      let richText = RichText.makeText({text: newText})
      richText->RichText.detectFacetsWithoutResolution
      setDescriptionRt(richText)
    }, [setDescriptionRt])
    let title = switch (list, isCurateList) {
    | (Some(_), true) => l(Lingui.msgTag`Edit user list`)
    | (Some(_), false) => l(Lingui.msgTag`Edit moderation list`)
    | (None, true) => l(Lingui.msgTag`Create user list`)
    | (None, false) => l(Lingui.msgTag`Create moderation list`)
    }
    let displayNamePlaceholder = isCurateList
      ? l(Lingui.msgTag`e.g. Great Posters`)
      : l(Lingui.msgTag`e.g. Spammers`)
    let descriptionPlaceholder = isCurateList
      ? l(Lingui.msgTag`e.g. The posters who never miss.`)
      : l(Lingui.msgTag`e.g. Users that repeatedly reply with ads.`)
    let errorStyle = () => Style.Array([
      RescriptUi.textSm,
      RescriptUi.mtXs,
      RescriptUi.fontBold,
      Style.Object(dict{"color": Bindings.JsValue.toUnknown(t.palette->RescriptUi.negative400)}),
    ])
    <CreateOrEditListUi.ScrollableInner
      label=title
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(500)})),
      ])}
      contentContainerStyle={Style.Array([RescriptUi.px0, RescriptUi.pt0])}
      header={<ProfileEditFormUi.Header renderLeft=cancelButton renderRight=saveButton>
        <DraftUi.HeaderText>{React.string(title)}</DraftUi.HeaderText>
      </ProfileEditFormUi.Header>}
    >
      {isUpdateListError
        ? <ProfileEditFormUi.ErrorMessage message={ProfileListUi.cleanError(updateListError)} />
        : Bindings.ReactElements.falseNode}
      {isCreateListError
        ? <ProfileEditFormUi.ErrorMessage message={ProfileListUi.cleanError(createListError)} />
        : Bindings.ReactElements.falseNode}
      {imageError != ""
        ? <ProfileEditFormUi.ErrorMessage message=imageError />
        : Bindings.ReactElements.falseNode}
      <Bindings.NativeView
        style={Style.Array([RescriptUi.ptXl, RescriptUi.pxXl, RescriptUi.gapXl])}
      >
        <Bindings.NativeView>
          <ProfileLinkDialogUi.LabelText>
            {Lingui.trans(Lingui.msgTag`List avatar`)}
          </ProfileLinkDialogUi.LabelText>
          <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
            <CreateOrEditListUi.EditableAvatar
              size=80.0 avatar=listAvatar onSelectNewAvatar kind=#list
            />
          </Bindings.NativeView>
        </Bindings.NativeView>
        <Bindings.NativeView>
          <ProfileLinkDialogUi.LabelText>
            {Lingui.trans(Lingui.msgTag`List name`)}
          </ProfileLinkDialogUi.LabelText>
          <ProfileEditFormUi.FieldRoot isInvalid={displayNameTooLong || displayNameTooShort}>
            <ProfileEditFormUi.Input
              value=displayName
              onChangeText=onChangeDisplayName
              label={l(Lingui.msgTag`Name`)}
              placeholder=displayNamePlaceholder
              testID="editListNameInput"
            />
          </ProfileEditFormUi.FieldRoot>
          {displayNameTooLong || displayNameTooShort
            ? <RescriptUi.Text style={errorStyle()}>
                {displayNameTooLong
                  ? nameWarning(\"DISPLAY_NAME_MAX_GRAPHEMES")
                  : displayNameTooShort
                  ? Lingui.trans(Lingui.msgTag`List must have a name.`)
                  : React.null}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
        <Bindings.NativeView>
          <ProfileLinkDialogUi.LabelText>
            {Lingui.trans(Lingui.msgTag`List description`)}
          </ProfileLinkDialogUi.LabelText>
          <ProfileEditFormUi.FieldRoot isInvalid=descriptionTooLong>
            <ProfileEditFormUi.Input
              value={descriptionRt->RichText.text}
              onChangeText=onChangeDescription
              multiline=true
              label={l(Lingui.msgTag`Description`)}
              placeholder=descriptionPlaceholder
              testID="editListDescriptionInput"
            />
          </ProfileEditFormUi.FieldRoot>
          {descriptionTooLong
            ? <RescriptUi.Text style={errorStyle()}>
                {descriptionWarning(\"DESCRIPTION_MAX_GRAPHEMES")}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode}
        </Bindings.NativeView>
      </Bindings.NativeView>
    </CreateOrEditListUi.ScrollableInner>
  }
}

@react.component
let make = (
  ~control,
  ~list: option<Graph.listView>=?,
  ~purpose: option<string>=?,
  ~onSave=?,
  ~initialValues: option<CreateOrEditListUi.initialValues>=?,
) => {
  let l = Lingui.useLingui().translate
  let cancelControl = BadgeUi.useDialogControl()
  let (dirty, setDirty) = Bindings.ReactState.useBoolState(false)
  React.useEffect1(() => {
    if AvatarReadOnlyUi.isWeb && dirty {
      let abortController = Bindings.Abort.make()
      Bindings.BrowserBeforeUnload.addEventListener(
        evt => evt->Bindings.BrowserBeforeUnload.preventDefault,
        {signal: abortController->Bindings.Abort.signal},
      )
      Some(() => abortController->Bindings.Abort.abort)
    } else {
      None
    }
  }, [dirty])
  let onPressCancel = React.useCallback3(() =>
    if dirty {
      cancelControl->BadgeUi.openDialog
    } else {
      control->BadgeUi.close
    }
  , (dirty, control, cancelControl))
  <CreateOrEditListUi.Outer
    control
    nativeOptions={{preventDismiss: dirty, fullHeight: true}}
    testID="createOrEditListDialog"
  >
    <DialogInner list purpose onSave setDirty onPressCancel initialValues />
    <DraftUi.Prompt.Basic
      control=cancelControl
      title={l(Lingui.msgTag`Discard changes?`)}
      description={l(Lingui.msgTag`Are you sure you want to discard your changes?`)}
      onConfirm={() => control->BadgeUi.close}
      confirmButtonCta={l(Lingui.msgTag`Discard`)}
      confirmButtonColor=#negative
    />
  </CreateOrEditListUi.Outer>
}

let \"CreateOrEditListDialog" = make
