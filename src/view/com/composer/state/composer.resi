type state = ComposerDraftTypes.state
type action = ComposerDraftTypes.action
type postAction = ComposerDraftTypes.postAction
type post = ComposerDraftTypes.post
type embed = ComposerDraftTypes.embed
type thread = ComposerDraftTypes.thread
type initialOptions = ComposerDraftTypes.initialOptions
let \"LEGACY_IMAGES_EMBED_MAX": int
let \"MAX_GALLERY_IMAGES": int
let legacyImagesEmbedMax: int
let maxGalleryImages: int
let composerReducer: (state, action) => state
let isRecordEmbedUri: string => bool
let hasRecordEmbed: embed => bool
let createComposerState: initialOptions => state

let replaceThreadPosts: (thread, array<post>) => thread
