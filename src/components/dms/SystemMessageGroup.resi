type props = {
  item: GroupSystemMessages.groupItem,
  expanded: bool,
  onToggle: string => unit,
  relatedProfiles: GetSystemMessageInfo.relatedProfiles,
}

let \"SystemMessageGroup": React.component<props>

let make: React.component<props>
