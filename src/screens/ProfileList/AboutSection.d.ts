import {type ListRef} from '#/view/com/util/List'
import {type app} from '#/lexicons'

interface SectionRef {
  scrollToTop: () => void
}

interface AboutSectionProps {
  ref?: React.Ref<SectionRef>
  list: app.bsky.graph.defs.ListView
  onPressAddUser: () => void
  headerHeight: number
  scrollElRef: ListRef
}

export declare function AboutSection(
  props: AboutSectionProps,
): React.JSX.Element
export {AboutSection as make}
