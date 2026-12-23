type author = Bindings.ProfileModeration.view
type post = {author: author, uri: string}
type iconProps = {post: post, linkDisabled?: bool}
type labelProps = {post: post}
let \"EditedIcon": React.component<iconProps>
let \"EditedLabel": React.component<labelProps>
