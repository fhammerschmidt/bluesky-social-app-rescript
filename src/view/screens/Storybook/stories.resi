type emptyProps = {}
type story = {id: string, title: string, component: React.component<emptyProps>}
type group = {title: string, stories: array<story>}
let storyGroups: array<group>
let \"STORY_GROUPS": array<group>
let findStory: option<string> => option<story>
