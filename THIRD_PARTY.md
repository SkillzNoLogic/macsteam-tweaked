# Third-party components

This combined application retains component source trees and original license notices. Consult each component LICENSE for its terms.

- macsteam: https://github.com/crghofficial/macsteam — macsteam-main/LICENSE.
- NotProton 1.3.1: https://github.com/NotProtonNot/NotProton — NotProton-main/LICENSE and component-specific LICENSE files.
- MacGameFix 2.1.1: https://github.com/MathiasKowoll/MacGameFix — GPL-3.0-or-later, MacGameFix-main/LICENSE.
- Sparkle 2.10.0: https://github.com/sparkle-project/Sparkle — its bundled license.
- Dobby: pinned by macsteam-main/Makefile; fetched at build time.

The release builder downloads SHA-256-pinned upstream archives for NotProton runtime payloads and MacGameFix catalogs, installers, plugins, and helpers. Corresponding source and notices are retained in the component trees. MacGameFix also supplies corresponding Wine source archives in its v2.1.1 release assets; see engine/sources.

Fork changes expose component views as library adapters, route them through macsteam-ui, preserve command-line helpers, and disable upstream whole-app replacement. Catalog updates retain upstream verification.
