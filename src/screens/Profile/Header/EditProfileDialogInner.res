module Lingui = Bindings.Lingui

type props = {
  profile: Bindings.ProfileModeration.view,
  onUpdate: option<unit => unit>,
  setDirty: bool => unit,
  onPressCancel: unit => unit,
}

let initialString = value =>
  switch value {
  | Some(value) if Bindings.JsValue.isTruthy(value) => value
  | _ => ""
  }

let make = React.component(({profile, onUpdate, setDirty, onPressCancel}: props) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let control = AfterReportUi.useDialogContext()
  // The dialog contents mount per open.
  Once.useCallOnce(Some(() => PostUi.metric(ax, "profile:edit:open", dict{})))(None)
  let verification = VerificationState.useSimpleVerificationState({
    VerificationState.profile: profile,
  })
  let {
    mutateAsync: updateProfileMutation,
    error: updateProfileError,
    isError: isUpdateProfileError,
  } = ProfileEditStateUi.useProfileUpdateMutation()
  // Lock the whole transaction, even before React re-renders the disabled button.
  let (isSaving, setIsSaving) = Bindings.ReactState.useBoolState(false)
  let isSavingRef = React.useRef(false)
  let (imageError, setImageError) = Bindings.ReactState.useStringState("")
  let initialDisplayName = initialString(profile->Bindings.ProfileModeration.displayName)
  let (displayName, setDisplayName) = Bindings.ReactState.useStringState(initialDisplayName)
  let initialDescription = initialString(profile->Bindings.ProfileModeration.description)
  let (description, setDescription) = Bindings.ReactState.useStringState(initialDescription)
  let initialPronouns = initialString(profile->Bindings.ProfileModeration.pronouns)
  let (pronouns, setPronouns) = Bindings.ReactState.useStringState(initialPronouns)
  let pronounsControl = BadgeUi.useDialogControl()
  let (userBanner, setUserBanner) = Bindings.ReactState.useNullableStringState(
    profile->Bindings.ProfileModeration.banner,
  )
  let (userAvatar, setUserAvatar) = Bindings.ReactState.useNullableStringState(
    profile->Bindings.ProfileModeration.avatar,
  )
  let (newUserBanner, setNewUserBanner) = ProfileEditStateUi.useImageState()
  let (newUserAvatar, setNewUserAvatar) = ProfileEditStateUi.useImageState()
  let linksEnabled = ProfileEditStateUi.useCanEditProfileLinks()
  let {data: storedLinks} = ProfileEditStateUi.useOwnProfileLinksQuery(
    profile->Bindings.ProfileModeration.did,
    {"enabled": linksEnabled},
  )
  let writeProfileLinks = ProfileEditStateUi.useWriteProfileLinks()
  let setOwnProfileLinksCache = ProfileEditStateUi.useSetOwnProfileLinksCache()
  let (editedLinks, setEditedLinks) = Bindings.ReactState.useEmptyArrayState()
  let links = switch editedLinks {
  | Some(links) => Nullable.make(links)
  | None => storedLinks
  }
  let linksLoaded = Bindings.JsValue.isTruthy(storedLinks)
  React.useEffect2(() => {
    switch storedLinks {
    | Nullable.Value(storedLinks) if linksEnabled =>
      PostUi.metric(
        ax,
        "profile:links:editorOpen",
        dict{"linkCount": Bindings.JsValue.toUnknown(storedLinks->Array.length)},
      )
    | _ => ()
    }
    None
  }, (linksEnabled, linksLoaded))
  let (isDraggingLinks, setIsDraggingLinks) = Bindings.ReactState.useBoolState(false)
  let sheetDragWasDisabled = React.useRef(false)
  let profileDirty =
    displayName != initialDisplayName ||
    description != initialDescription ||
    pronouns != initialPronouns ||
    userAvatar !== profile->Bindings.ProfileModeration.avatar ||
    userBanner !== profile->Bindings.ProfileModeration.banner
  let linksDirty = switch (editedLinks, storedLinks) {
  | (Some(edited), Nullable.Value(stored)) => !ProfileEditStateUi.sameProfileLinks(edited, stored)
  | _ => false
  }
  let dirty = profileDirty || linksDirty
  React.useEffect2(() => {
    setDirty(dirty)
    None
  }, (dirty, setDirty))
  let onSelectNewAvatar = React.useCallback3(
    img =>
      ProfileEditStateUi.selectProfileImage(
        #avatar,
        img,
        setNewUserAvatar,
        setUserAvatar,
        setImageError,
      ),
    (setNewUserAvatar, setUserAvatar, setImageError),
  )
  let onSelectNewBanner = React.useCallback3(
    img =>
      ProfileEditStateUi.selectProfileImage(
        #banner,
        img,
        setNewUserBanner,
        setUserBanner,
        setImageError,
      ),
    (setNewUserBanner, setUserBanner, setImageError),
  )
  let onPressSave = React.useCallback(() =>
    ProfileEditStateUi.saveProfile({
      isSavingRef,
      setIsSaving,
      setImageError,
      linksDirty,
      editedLinks,
      storedLinks,
      writeProfileLinks,
      updateProfileMutation,
      profile,
      displayName,
      description,
      pronouns,
      initialPronouns,
      newUserAvatar,
      newUserBanner,
      ax,
      setOwnProfileLinksCache,
      control,
      onUpdate,
      l,
      i18n,
    })
  , (
    updateProfileMutation,
    profile,
    onUpdate,
    control,
    displayName,
    description,
    pronouns,
    initialPronouns,
    newUserAvatar,
    newUserBanner,
    setImageError,
    l,
    i18n,
    editedLinks,
    linksDirty,
    storedLinks,
    ax,
    writeProfileLinks,
    setOwnProfileLinksCache,
  ))
  let displayNameTooLong = Helpers.isOverMaxGraphemeCount({
    text: String(displayName),
    maxCount: ProfileEditFormUi.maxDisplayName,
  })
  let descriptionTooLong = Helpers.isOverMaxGraphemeCount({
    text: String(description),
    maxCount: ProfileEditFormUi.maxDescription,
  })
  let cancelButton = React.useCallback2(
    () => ProfileEditForm.cancelButton(l, onPressCancel),
    (onPressCancel, l),
  )
  let saveButton = React.useCallback7(
    () =>
      ProfileEditForm.saveButton(
        l,
        t,
        dirty,
        onPressSave,
        isSaving,
        displayNameTooLong,
        descriptionTooLong,
      ),
    (l, t, dirty, onPressSave, isSaving, displayNameTooLong, descriptionTooLong),
  )
  ProfileEditForm.render({
    l,
    t,
    isDraggingLinks,
    cancelButton,
    saveButton,
    userBanner,
    onSelectNewBanner,
    userAvatar,
    onSelectNewAvatar,
    isUpdateProfileError,
    updateProfileError,
    imageError,
    displayNameTooLong,
    displayName,
    setDisplayName,
    showVerificationWarning: verification.isVerified &&
    verification.role == #default &&
    displayName != initialDisplayName,
    descriptionTooLong,
    description,
    setDescription,
    pronouns,
    pronounsControl,
    setPronouns,
    linksEnabled,
    links,
    did: profile->Bindings.ProfileModeration.did,
    setEditedLinks,
    onDragStateChange: dragging => {
      setIsDraggingLinks(dragging)
      if dragging {
        sheetDragWasDisabled.current = control->ProfileEditStateUi.disableDrag
        control->ProfileEditStateUi.setDisableDrag(true)
      } else {
        control->ProfileEditStateUi.setDisableDrag(sheetDragWasDisabled.current)
      }
    },
  })
})
