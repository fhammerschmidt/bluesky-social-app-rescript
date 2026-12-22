@unboxed
type linkable = Text(string) | Link({link: string})

let detectLinkables: string => array<linkable>
