type props = {
  item: GroupSystemMessages.item,
  expanded: bool,
  onToggle: string => unit,
  relatedProfiles: GetSystemMessageInfo.relatedProfiles,
}

let \"SystemMessageGroup": React.component<props>
