type payload = {@as("type") kind: string, uris: array<string>}

module TextInputWrapper = {
  type props = {onPaste: payload => unit, style: NativeStyle.t, children: React.element}
  @module("expo-paste-input") external make: React.component<props> = "TextInputWrapper"
}
