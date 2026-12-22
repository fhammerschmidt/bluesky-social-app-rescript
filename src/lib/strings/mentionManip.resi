type foundMention = {value: string, index: int}

let getMentionAt: (string, int) => option<foundMention>
let insertMentionAt: (string, int, string) => string
