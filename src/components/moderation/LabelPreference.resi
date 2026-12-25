type preference = UseLabelBehaviorDescription.preference
type childProps = {children?: React.element}
type contentProps = {children?: React.element, name: string, description: string}

type buttonsProps = {
  name: string,
  values: array<string>,
  onChange: array<string> => unit,
  ignoreLabel?: string,
  warnLabel?: string,
  hideLabel?: string,
  disabled?: bool,
}

type globalProps = {labelDefinition: UseLabelInfo.definition, disabled?: bool}
type labelerProps = {labelDefinition: UseLabelInfo.definition, disabled?: bool, labelerDid?: string}

let \"Outer": React.component<childProps>
let \"Content": React.component<contentProps>
let \"Buttons": React.component<buttonsProps>
let \"GlobalLabelPreference": React.component<globalProps>
let \"LabelerLabelPreference": React.component<labelerProps>
