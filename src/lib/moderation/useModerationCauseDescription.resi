type sourceList = {name: string}
type source = {@as("type") kind: string, did: string, list: sourceList}

type cause = {
  @as("type") kind: string,
  source: source,
  label: UseLabelInfo.label,
  labelDef: Nullable.t<UseLabelInfo.definition>,
}

type description = {
  icon: TEMPLATE.icon,
  name: string,
  description: string,
  source?: string,
  sourceDisplayName?: string,
  sourceType?: string,
  sourceAvi?: string,
  sourceDid?: string,
  isSubjectAccount?: bool,
}

let useModerationCauseDescription: Nullable.t<cause> => description
