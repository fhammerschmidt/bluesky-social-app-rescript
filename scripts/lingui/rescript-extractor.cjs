const fs = require('node:fs/promises')
const path = require('node:path')
const {transformAsync} = require('@babel/core')
const {
  default: babelExtractor,
  extractFromFileWithBabel,
  getBabelParserOptions,
} = require('@lingui/cli/api/extractors/babel')
const rescriptMacroImports = require('./rescript-macro-imports.cjs')

const rescriptExtractor = {
  match: filename => filename.endsWith('.res'),
  async extract(filename, source, onMessageExtracted, ctx) {
    const generated = filename + '.js'
    let code, compilerMap
    try {
      code = await fs.readFile(generated, 'utf8')
      compilerMap = JSON.parse(await fs.readFile(generated + '.map', 'utf8'))
    } catch (error) {
      throw new Error(
        `Build ReScript with linked source maps before extracting messages: ${filename}`,
        {cause: error},
      )
    }

    // The compiler's map sources are relative to the emitted module. Lingui
    // needs original absolute paths so catalog origins stay rooted in src.
    const sources = compilerMap.sources.map(source =>
      path.resolve(
        path.dirname(generated),
        compilerMap.sourceRoot || '',
        source,
      ),
    )
    const sourceIndex = sources.indexOf(path.resolve(filename))
    if (
      sourceIndex !== -1 &&
      compilerMap.sourcesContent?.[sourceIndex] !== source
    ) {
      throw new Error(
        `Rebuild ReScript before extracting messages: ${filename}`,
      )
    }

    // Compose the adapter's source map with the actual compiler map, then use
    // Lingui's supported macro/extraction API rather than a separate parser.
    const sourceMap = {...compilerMap, sources, sourceRoot: undefined}
    const adapted = code.includes('@lingui/core/macro')
      ? await transformAsync(code, {
          filename: generated,
          babelrc: false,
          configFile: false,
          sourceMaps: true,
          inputSourceMap: sourceMap,
          plugins: [rescriptMacroImports],
        })
      : {code, map: sourceMap}
    await extractFromFileWithBabel(
      generated,
      adapted.code,
      message => {
        if (!message.origin[0]?.endsWith('.res')) {
          throw new Error(
            `Missing ReScript source location for message ${message.id} in ${filename}`,
          )
        }
        onMessageExtracted(message)
      },
      {...ctx, sourceMaps: adapted.map},
      {
        plugins: getBabelParserOptions(
          generated,
          ctx.linguiConfig.extractorParserOptions,
        ),
      },
    )
  },
}

module.exports = [
  rescriptExtractor,
  {
    ...babelExtractor,
    // Ambient declarations have no runtime messages; generated JS is already
    // covered by the original ReScript source above.
    match: filename =>
      !filename.endsWith('.d.ts') &&
      !filename.endsWith('.res.js') &&
      babelExtractor.match(filename),
  },
]
