let useSetTitle = title => {
  let navigation = ReactNavigation.useNavigation()
  let numUnread = Unread.useUnreadNotifications()
  React.useEffect3(() => {
    switch title {
    | Some(title) if title !== "" =>
      ReactNavigation.setTitle(navigation, {title: Headings.bskyTitle(title, Some(numUnread))})
    | _ => ()
    }
    None
  }, (title, navigation, numUnread))
}
