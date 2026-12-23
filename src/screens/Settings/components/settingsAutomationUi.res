module Style = Bindings.NativeStyle

type profileRecord = dict<unknown>

type update = {
  profile: Bindings.ProfileModeration.view,
  updates: profileRecord => profileRecord,
  checkCommitted: Nullable.t<Bindings.ProfileModeration.view> => bool,
}

type mutationCallbacks = {onSuccess: unit => unit}
type mutation = {mutate: (update, mutationCallbacks) => unit, isPending: bool}

@module("#/state/queries/profile")
external useProfileUpdateMutation: unit => mutation = "useProfileUpdateMutation"

@module("#/state/queries/post-feed") external feedKey: string = "RQKEY_ROOT"
@module("#/state/queries/usePostThread/types") external threadKey: string = "postThreadQueryKeyRoot"

module UserAvatar = {
  type props = {size: float, avatar: Nullable.t<string>, @as("type") kind: [#labeler | #user]}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

type iosOffset = {ios: float}
@module("#/alf") external platformOffset: iosOffset => Nullable.t<float> = "platform"
@get external bgContrast50: RescriptUi.themeAtoms => RescriptUi.colorAtom = "bg_contrast_50"
@module("#/alf") @scope("atoms") external pXl: Style.t = "p_xl"
@module("#/alf") @scope("atoms") external gapXl: Style.t = "gap_xl"
@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"
@module("#/alf") @scope("atoms") external alignBaseline: Style.t = "align_baseline"
@module("#/alf") @scope("atoms") external textXl: Style.t = "text_xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external prXs: Style.t = "pr_xs"
