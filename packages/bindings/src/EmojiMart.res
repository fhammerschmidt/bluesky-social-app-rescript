type emoji
type data = {emojis: dict<emoji>}
type skin = {@as("native") native_: string}
@get external id: emoji => string = "id"
@get external skins: emoji => array<skin> = "skins"
