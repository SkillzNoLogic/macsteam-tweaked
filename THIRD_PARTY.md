# Third-party components

This combined application retains component source trees and original license notices. Consult each component LICENSE for its terms.

- macsteam: https://github.com/crghofficial/macsteam — macsteam-main/LICENSE.
- NotProton 1.3.1: https://github.com/NotProtonNot/NotProton — NotProton-main/LICENSE and component-specific LICENSE files.
- MacGameFix 2.1.1: https://github.com/MathiasKowoll/MacGameFix — GPL-3.0-or-later, MacGameFix-main/LICENSE.
- Sparkle 2.10.0: https://github.com/sparkle-project/Sparkle — its bundled license.
- Dobby: pinned by macsteam-main/Makefile; fetched at build time.

The release builder downloads SHA-256-pinned upstream archives for NotProton runtime payloads and MacGameFix catalogs, installers, plugins, and helpers. Corresponding source and notices are retained in the component trees. MacGameFix also supplies corresponding Wine source archives in its v2.1.1 release assets; see engine/sources.

Fork changes expose component views as library adapters, route them through macsteam-ui, preserve command-line helpers, and disable upstream whole-app replacement. Catalog updates retain upstream verification.

## Definitive compatibility changes

Imported from Falhoo/macSteam-Definitive at b066131429865f91824dc8d6adf12789c3df8e30 (AGPL-3.0, license retained): C dylib fixes, signature databases, config preservation, achievement cache bridge and regression probes. This includes achievement schema discovery through Steam's reviews API, per-account achievement caches, stats-response sanitization, live config refresh, ticket/license fixes, shared-library/cloud UI fixes and shell-style launch-option handling.

The CrossOver download UI uses the same official CodeWeavers demo archive pattern and signature-verification approach, with normal trial/license activation. No sealed installer resource or license patch is included. Store/OnlineFix account services and CloudRedirect remain separate integrations and are not claimed as part of this release.
