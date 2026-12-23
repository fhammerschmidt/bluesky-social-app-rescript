type innerProps = {
  titleText?: React.element,
  subtitleText?: React.element,
  currentLanguages?: array<string>,
  onSelectLanguages?: array<string> => unit,
  maxLanguages?: float,
}

type props = {
  control: BadgeUi.dialogControl,
  titleText?: React.element,
  subtitleText?: React.element,
  currentLanguages?: array<string>,
  onSelectLanguages: array<string> => unit,
  maxLanguages?: float,
}

let \"DialogInner": React.component<innerProps>
let \"LanguageSelectDialog": React.component<props>
let make: React.component<props>
