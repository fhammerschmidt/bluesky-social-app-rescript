type sharedNavTab = [#Home | #Search | #Messages | #Notifications | #MyProfile]
type sidebarTab = [sharedNavTab | #Atmosphere | #Feeds | #Lists | #Bookmarks | #Settings]

let navItem = tab =>
  switch tab {
  | #Home => #home
  | #Search => #search
  | #Messages => #chat
  | #Notifications => #notifications
  | #MyProfile => #profile
  }

let \"TAB_TO_NAV_ITEM" = {
  "Home": navItem(#Home),
  "Search": navItem(#Search),
  "Messages": navItem(#Messages),
  "Notifications": navItem(#Notifications),
  "MyProfile": navItem(#MyProfile),
}
