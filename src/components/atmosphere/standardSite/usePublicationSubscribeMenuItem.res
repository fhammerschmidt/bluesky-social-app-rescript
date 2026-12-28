type item = {label: string, icon: React.component<dict<unknown>>, onPress: unit => unit}

@inline(never)
let labelFor = (l, title, isLiked) =>
  switch (isLiked, title === "") {
  | (true, false) =>
    l(
      Lingui.msg({
        message: `Unsubscribe from ${title}`,
        comment: "Menu item. {title} is the name of a publication.",
      }),
    )
  | (true, true) => l(Lingui.msgTag`Unsubscribe from publication`)
  | (false, false) =>
    l(
      Lingui.msg({
        message: `Subscribe to ${title}`,
        comment: "Menu item. {title} is the name of a publication.",
      }),
    )
  | (false, true) => l(Lingui.msgTag`Subscribe to publication`)
  }

let usePublicationSubscribeMenuItem = publication => {
  let {translate: l} = Lingui.useLingui()
  let view = switch publication {
  | Some(view) => UseAtmosphereLike.toSubscribableView(view)
  | None => {
      UseAtmosphereLike.title: Nullable.undefined,
      likeCount: Nullable.undefined,
      viewer: Nullable.undefined,
      associatedRefs: Nullable.undefined,
    }
  }
  let {canLike, isLiked, toggle} = UseAtmosphereLike.useAtmosphereLike(
    view,
    #subscribe,
    #cardMenu,
    {subject: publication->Option.map(view => AtmosphereWelcomeState.Subscribe({view: view}))},
  )
  let? Some(publication) = publication
  if !canLike {
    None
  } else {
    let title = publication.title->String.trim
    Some({
      label: labelFor(l, title, isLiked),
      icon: isLiked
        ? SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"
        : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
      onPress: toggle,
    })
  }
}
