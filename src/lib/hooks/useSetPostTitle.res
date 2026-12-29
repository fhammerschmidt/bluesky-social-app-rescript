// Keep the route title when the author is not known or has an invalid handle.
let useSetPostTitle = author => {
  let {translate: l} = Lingui.useLingui()
  UseSetTitle.useSetTitle(
    switch author {
    | Some(author) if !Handles.isInvalidHandle(ProfileModeration.handle(author)) =>
      Some(l(Lingui.msgTag`Post by @${Lingui.Text(ProfileModeration.handle(author))}`))
    | _ => None
    },
  )
}
