@module("@emoji-mart/data") external data: EmojiMart.data = "default"
let getEmojis = () => import(data)
