module Style = Bindings.NativeStyle
module Ui = RescriptUi

type popupProps = {children?: React.element, onEmojiSelected: string => unit}
type triggerState = {hovered: bool, focused: bool, pressed: bool}

type triggerChild = {
  @as("IS_NATIVE") isNative: bool,
  control: BadgeUi.dialogControl,
  state: triggerState,
  props: dict<unknown>,
}

type reactionProps = {
  message: DmLexicon.message,
  children?: triggerChild => React.element,
  onEmojiSelect: string => unit,
}

type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"
let emojis = ["❤️", "👍", "😂", "👀", "😭"]
@module("#/alf") @scope("atoms") external plLg: Style.t = "pl_lg"
@module("#/alf") @scope("atoms") external prMd: Style.t = "pr_md"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@module("#/alf") @scope("atoms") external right0: Style.t = "right_0"
@module("#/alf") @scope("atoms") external left0: Style.t = "left_0"
@module("#/alf") @scope("atoms") external pXs: Style.t = "p_xs"
@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"
@module("#/alf") @scope("atoms") external shadowMd: Style.t = "shadow_md"
@module("#/alf") @scope("atoms") external flex: Style.t = "flex"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@get external negative100: Ui.palette => string = "negative_100"
@get external primary200: Ui.palette => string = "primary_200"
@get external contrast1000: Ui.palette => string = "contrast_1000"
