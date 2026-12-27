// Keep the numeric public enum used by the existing TS landing screens.
type t =
  | @as(0) Splash
  | @as(1) Login
  | @as(2) CreateAccount
  | @as(3) StarterPack
  | @as(4) GroupChatJoinRequest

@unboxed type enumValue = Numeric(int) | Label(string)

let legacyEnum = dict{
  "0": Label("S_LoginOrCreateAccount"),
  "1": Label("S_Login"),
  "2": Label("S_CreateAccount"),
  "3": Label("S_StarterPack"),
  "4": Label("S_GroupChatJoinRequest"),
  "S_LoginOrCreateAccount": Numeric(0),
  "S_Login": Numeric(1),
  "S_CreateAccount": Numeric(2),
  "S_StarterPack": Numeric(3),
  "S_GroupChatJoinRequest": Numeric(4),
}

@module("react") external useState: t => (t, t => unit) = "useState"
