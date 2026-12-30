// The same raw button callback/options contract is forwarded on both platforms.
type button = {
  text?: string,
  style?: [#default | #cancel | #destructive],
  onPress?: unit => unknown,
}

type t = {alert: (string, option<string>, option<array<button>>) => unit}
@send external press: button => unknown = "onPress"
