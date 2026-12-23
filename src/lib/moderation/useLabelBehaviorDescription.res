module Lingui = Bindings.Lingui

type definition = UseLabelInfo.definition
type preference = [#ignore | #hide | #warn]

let useLabelBehaviorDescription = (def: definition, pref) => {
  let l = Lingui.useLingui().translate
  if pref == #ignore {
    l(Lingui.msg({message: "Off"}))
  } else if pref == #hide {
    l(Lingui.msg({message: "Hide"}))
  } else if def.blurs == "content" || def.blurs == "media" || def.severity == "alert" {
    l(Lingui.msg({message: "Warn"}))
  } else if def.severity == "inform" {
    l(Lingui.msg({message: "Show badge"}))
  } else {
    l(Lingui.msg({message: "Disabled"}))
  }
}

let useLabelLongBehaviorDescription = (def: definition, pref) => {
  let l = Lingui.useLingui().translate
  if pref == #ignore {
    l(Lingui.msg({message: "Disabled"}))
  } else if def.blurs == "content" {
    pref == #hide
      ? l(Lingui.msg({message: "Warn content and filter from feeds"}))
      : l(Lingui.msg({message: "Warn content"}))
  } else if def.blurs == "media" {
    pref == #hide
      ? l(Lingui.msg({message: "Blur images and filter from feeds"}))
      : l(Lingui.msg({message: "Blur images"}))
  } else if def.severity == "alert" {
    pref == #hide
      ? l(Lingui.msg({message: "Show warning and filter from feeds"}))
      : l(Lingui.msg({message: "Show warning"}))
  } else if def.severity == "inform" {
    pref == #hide
      ? l(Lingui.msg({message: "Show badge and filter from feeds"}))
      : l(Lingui.msg({message: "Show badge"}))
  } else {
    pref == #hide
      ? l(Lingui.msg({message: "Filter from feeds"}))
      : l(Lingui.msg({message: "Disabled"}))
  }
}
