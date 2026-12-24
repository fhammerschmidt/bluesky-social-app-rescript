// App-owned mutation callbacks are forwarded unchanged to the native transaction.
type updateMutation
type writeProfileLinks
type setOwnProfileLinksCache
type profileMutation = {mutateAsync: updateMutation, error: Nullable.t<unknown>, isError: bool}

@module("#/state/queries/profile")
external useProfileUpdateMutation: unit => profileMutation = "useProfileUpdateMutation"

@module("#/features/profileLinks")
external useCanEditProfileLinks: unit => bool = "useCanEditProfileLinks"

type linksQuery = {data: Nullable.t<array<ProfileLinkTypes.profileLink>>}

@module("#/features/profileLinks")
external useOwnProfileLinksQuery: (string, {"enabled": bool}) => linksQuery =
  "useOwnProfileLinksQuery"

@module("#/features/profileLinks")
external useWriteProfileLinks: unit => writeProfileLinks = "useWriteProfileLinks"

@module("#/features/profileLinks")
external useSetOwnProfileLinksCache: unit => setOwnProfileLinksCache = "useSetOwnProfileLinksCache"

@module("#/features/profileLinks")
external sameProfileLinks: (
  array<ProfileLinkTypes.profileLink>,
  array<ProfileLinkTypes.profileLink>,
) => bool = "sameProfileLinks"

@get external disableDrag: BadgeUi.dialogControl => bool = "disableDrag"
@send external setDisableDrag: (BadgeUi.dialogControl, bool) => unit = "setDisableDrag"

// This exact state stores app ImageMeta objects, never function-valued updates.
type image = Nullable.t<MediaImageTypes.imageMeta>
@module("react") external useImageState: unit => (image, image => unit) = "useState"

@module("./profileEditNativeActions")
external selectProfileImage: (
  [#avatar | #banner],
  Null.t<MediaImageTypes.imageMeta>,
  image => unit,
  Nullable.t<string> => unit,
  string => unit,
) => unit = "selectProfileImage"

type saveArgs = {
  isSavingRef: React.ref<bool>,
  setIsSaving: bool => unit,
  setImageError: string => unit,
  linksDirty: bool,
  editedLinks: option<array<ProfileLinkTypes.profileLink>>,
  storedLinks: Nullable.t<array<ProfileLinkTypes.profileLink>>,
  writeProfileLinks: writeProfileLinks,
  updateProfileMutation: updateMutation,
  profile: Bindings.ProfileModeration.view,
  displayName: string,
  description: string,
  pronouns: string,
  initialPronouns: string,
  newUserAvatar: image,
  newUserBanner: image,
  ax: PostUi.analytics,
  setOwnProfileLinksCache: setOwnProfileLinksCache,
  control: BadgeUi.dialogControl,
  onUpdate: option<unit => unit>,
  l: Bindings.Lingui.descriptor => string,
  i18n: Bindings.Lingui.i18n,
}

@module("./profileEditNativeActions")
external saveProfile: saveArgs => promise<unit> = "saveProfile"
