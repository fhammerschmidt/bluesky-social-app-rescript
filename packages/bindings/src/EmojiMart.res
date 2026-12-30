type emoji
type data = {emojis: dict<emoji>}
type skin = {@as("native") native_: string}
@get external id: emoji => string = "id"
@get external skins: emoji => array<skin> = "skins"

// Selection payload from @emoji-mart/react, distinct from a glyph data entry.
type selected = {
  aliases?: array<string>,
  emoticons: array<string>,
  id: string,
  keywords: array<string>,
  name: string,
  @as("native") native_: string,
  shortcodes?: string,
  unified: string,
  skin?: float,
}

type initOptions = {data: data}
@module("emoji-mart") external init: initOptions => unknown = "init"

module Picker = {
  type props = {autoFocus: bool, onEmojiSelect: selected => unit}
  @module("@emoji-mart/react") external make: React.component<props> = "default"
}
