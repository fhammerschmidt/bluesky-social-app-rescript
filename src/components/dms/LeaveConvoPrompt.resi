type props = {
  control: BadgeUi.dialogControl,
  convoId: string,
  currentScreen: [#list | #conversation],
  hasMessages?: bool,
}

let \"LeaveConvoPrompt": React.component<props>
