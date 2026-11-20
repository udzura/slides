# Road (Load) to Miyazaki

A five-minute English lightning talk for [福岡Tech LT大忘年会 2026](https://moneyforward.connpass.com/event/411467/). Edit the slides and timed speaker notes in `slides.md`. The talk uses Slidev, Vue, and locally bundled fonts and artwork.

## Present

From this directory, run `npm ci` and `npm run dev`. Open the local URL printed by Slidev. Use the right arrow or space to advance. The conference ticket, Ruby version and Wardite startup time each have a click reveal. Use the presentation toolbar for presenter mode and fullscreen.

## Build

`npm run build` writes the static site to `../docs/2026/fukuoka-year-end-party/`, with the GitHub Pages base path `/slides/2026/fukuoka-year-end-party/` and hash navigation. Run `npm run preview` to serve the built site locally over HTTP. The build does not publish it.

## Measurements

The two speedups use the same 100,000-round integer workload, input, checksum and whole-process timing from the [Wardite engine comparison of November 4](https://github.com/udzura/wardite/blob/9d8d8c42c610f1a2a165457fdabd4c06d046126f/benchmark/README.md#full-engine-comparison-2026-11-04). Each time is the mean of five fresh processes after two warmups. Both ratios use the original engine on CRuby as their baseline. The simplified addition example illustrates the [register-based VM](https://github.com/udzura/wardite/blob/0b56dda3767467c841a142fd5701755bcd9e00f2/docs/efflorescence.md#mir-and-execution).

The warm-start comparison uses Ruby 4.0.10, built from the [v4.0.10 source revision](https://github.com/ruby/ruby/tree/a704b7cd95a42cc0cf5f307137bf3aac0285b915) with WASI SDK 29.0, a 16 MiB Wasm stack and no optional extensions. The timings are from November 20. Commands, versions, Wasm digest, samples and medians are in [ruby-startup.json](data/ruby-startup.json). Each process printed the same Ruby version and exited successfully. Wasmtime ran natively and with `--target pulley64`, using its default cache settings. Wardite 1.3.1 used `~/.cache/wardite` for MIR and `~/.cache/wardite-ss` for startup snapshots. Separate traced checks confirmed MIR hits and snapshot restores. The main benchmark ran with tracing off: two warmups, then 20 measurements per configuration in balanced order. The 1-worker and 8-worker medians were 123.12 ms and 122.69 ms. The chart uses 8 workers. A separate 20-pair comparison with one worker measured 123.74 ms with tracing off and 123.63 ms with tracing on (stderr captured). WAMR ran in interpreter mode with a 4 MiB stack. The chart rounds medians to whole milliseconds.

[Spinel](https://github.com/matz/spinel) · [RubyKaigi 2027](https://rubykaigi.org/2027/) · [Wardite benchmark results](https://github.com/udzura/wardite/tree/main/benchmark/results)

## Artwork

The built-in ImageGen tool created the illustrations. The short CSS star-and-puff bursts take motion cues from [TELOPICTION No. 970](https://bside.telopict.com/no970/).

<details><summary>Image sources and generation prompts</summary>

- [Miyazaki pop postcard](assets/coast-pop.webp) — A contemporary Japanese pop candy-colored surf illustration for a Fukuoka Ruby lightning talk. Vertical 4:5 full-bleed art; a huge friendly sparkling faceted raspberry-red ruby gemstone SUN hangs above the bright turquoise Pacific off Miyazaki, Japan.  Close low-angle swooping foreground turquoise wave forms a dynamic curl in the lower left with rounded white foam and lilac cel-shadow, a pair of large dark purple palm trees on the right drawn with chunky clean lines, pale smaller distant shoreline. Large warm yellow sun halo behind the ruby, bubblegum-pink sky. Three little five-point yellow and white sticker stars. Strong screen graphics with bold dark-blue clean ink outlines, airbrushed pink shadow offset, bright flat colours, modern 2D Japanese motion graphics. Exuberant summery composition, high contrast, extremely legible at small size. No words, no numbers, no text, no logo, no borders or watermarks, no paper texture. Illustration, not a mockup.
- [Original postcard study](assets/coast.webp) — Portrait 4:5 ratio, full bleed vintage Japanese surf and travel poster illustration of the Miyazaki coast, no text, no letters, no logos, no frame. An enormous vermilion faceted ruby gemstone like a sun hanging low over the ultramarine Pacific Ocean, luminous butter-yellow sky, two dark navy tropical palm trees in the foreground raking in from the right edge, low coastline and white surf. Bold woodcut/risograph screenprinted ink shapes with speckled off-white paper, evocative 1970s tourist-poster flat silhouette and hand-carved flowing lines. Highly graphic, restrained palette of vermilion, butter yellow, ultramarine, warm ivory, inky navy. Frame the ruby large and central in upper half, foreground palms have fine feathery fronds, rhythmic sweeping waves in lower half. Outstanding editorial art. No typography whatsoever.
- [Ruby reading its obituary](assets/obituary.webp) — Landscape 5:4 humorous single-panel editorial cartoon without any text: a personified bright vermilion faceted ruby gemstone with humanlike gloved hands and two beady eyes looks over the top of a large folded cream newspaper at the viewer, one eyebrow raised in deadpan disbelief at reading its own obituary. The newspaper has tiny abstract broken black rules for columns and an unmistakable small dark silhouetted portrait of the exact same gem, no readable text, no letters. Atop the paper a large blank pale rectangular area where the imaginary headline could be. Crop close, one ruby face and one newspaper at a cafe table, tiny steam rising over coffee in the lower right. Classic 1950s flat editorial gouache and rough printed halftone on warm ivory paper, restrained warm off-white, dark navy, vermilion ink, buttery yellow background. Bold ink contours, wry expressive character, graphic design poster quality. No border, no lettering, no speech balloons.

</details>
