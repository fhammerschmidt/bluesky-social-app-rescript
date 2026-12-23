type EditedPost = {
  author: {did: string; handle: string}
  uri: string
}

export function EditedIcon(props: {
  post: EditedPost
  linkDisabled?: boolean
}): React.ReactElement
export function EditedLabel(props: {post: EditedPost}): React.ReactElement
