module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView

type listRecord = {uri: string, name: string}
type source = {@as("type") kind: string, list: listRecord}
type cause = {@as("type") kind: string, source: source}
type props = {control: BadgeUi.dialogControl, listBlocks: array<cause>}

module Outer = {
  type props = {control: BadgeUi.dialogControl, testID: string, children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Outer"
}

module Title = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "TitleText"
}

module Actions = {
  type props = {children: React.element}
  @module("#/components/Prompt") external make: React.component<props> = "Actions"
}

module Action = {
  type props = {cta: string, onPress: unit => unit}
  @module("#/components/Prompt") external make: React.component<props> = "Action"
}

module Close = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Close"
}

module SelectableText = {
  type props = {selectable: bool, style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

let \"BlockedByListDialog" = (props: props) => {
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  <Outer control={props.control} testID="blockedByListDialog">
    <Title>{React.string(l(Lingui.msg({message: "User blocked by list"})))}</Title>
    <View style={Style.Array([Ui.gapSm, Ui.pbLg])}>
      <SelectableText
        selectable=true
        style={Style.Array([Ui.textMd, Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
      >
        {React.string(
          l(
            Lingui.msg({
              message: "This account is blocked by one or more of your moderation lists. To unblock, please visit the lists directly and remove this user.",
            }),
          ),
        )}
        {React.string(" ")}
      </SelectableText>
      <Ui.Text
        style={Style.Array([Ui.textMd, Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
      >
        {React.string(l(Lingui.msg({message: "Lists blocking this user:"})))}
        {React.string(" ")}
        {props.listBlocks
        ->Array.mapWithIndex((block, i) =>
          if block.source.kind == "list" {
            let list = block.source.list
            <React.Fragment key={list.uri}>
              {i == 0 ? React.null : React.string(", ")}
              <Ui.InlineLinkText
                label={list.name}
                to={UrlHelpers.listUriToHref(list.uri)}
                style={Style.Array([Ui.textMd, Ui.leadingSnug])}
              >
                {React.string(list.name)}
              </Ui.InlineLinkText>
            </React.Fragment>
          } else {
            React.null
          }
        )
        ->React.array}
      </Ui.Text>
    </View>
    <Actions>
      <Action cta={l(Lingui.msg({message: "I understand"}))} onPress={() => ()} />
    </Actions>
    {React.jsx(Close.make, dict{})}
  </Outer>
}

let \"BlockedByListDialog" = React.component(\"BlockedByListDialog")
