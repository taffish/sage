# Sage

Sage matches mass spectra to peptides in a sequence database and reports match scores and quantification results.

Sage is developed by the [Sage project](https://github.com/lazear/sage). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `sage` · `0.14.7-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/sage/0.14.7-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/sage) and [GHCR](https://github.com/taffish/sage/pkgs/container/sage).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

Sage 0.14.7 provides `sage` for proteomics searches and quantification. The official binary still reports 0.14.6. Pass the JSON configuration directly after the launcher. Automatic command selection and run telemetry are disabled. Supply your own protein database and spectra.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install sage 0.14.7-r1
```

## Quick Start

Supply `config.json`, `proteins.fasta` and `spectra.MGF`. Reserve a fresh output directory.

```sh
taf-sage-v0.14.7-r1 --batch-size 2  -f proteins.fasta -o mgf-results  config.json spectra.MGF
```

Inspect the search results under `mgf-results/`.

## Usage

### Local Search

Sage requires a JSON configuration, a protein FASTA, and one or more spectrum
inputs. CLI paths override paths stored in the JSON configuration.

```sh
taf-sage \
  --batch-size 4 \
  -f proteins.fasta \
  -o sage-results \
  config.json \
  sample1.mzML sample2.mzML.gz
```

The same interface accepts MGF:

```sh
taf-sage --batch-size 2 \
  -f proteins.fasta -o mgf-results \
  config.json spectra.MGF
```

Sage also recognizes Bruker `.d`, `.tdf`, and `.tdf_bin` paths through its
built-in TDF reader. Preserve the complete Bruker dataset layout; a detached
single file may not contain everything required by the format.

### Command Mode

This app intentionally sets `command_mode = false`. Sage requires a JSON
configuration as its first positional argument and has no upstream subcommands;
automatic command mode would incorrectly try to execute `config.json` as a
container program. Disabling it preserves both normal upstream forms:

```sh
taf-sage config-with-all-paths.json
taf-sage -f proteins.fasta -o results config.json run.mzML
```

The wrapper remains a two-line pass-through and always inserts only upstream's
official telemetry-disable option. `sage-smoke` is an image validation helper,
not a public command-mode interface.

### TAFFISH help

```sh
taf-sage-v0.14.7-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/sage/0.14.7-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Outputs

The output directory is created when necessary. Existing files with standard
Sage names may be replaced, so use a dedicated directory for each run.

Normal TSV mode writes:

- `results.sage.tsv`: peptide-spectrum matches and scores;
- `results.json`: resolved inputs, settings, version, and output paths;
- `tmt.tsv`: when isobaric quantification produces reporter-ion results;
- `lfq.tsv`: when label-free quantification is enabled and applicable.

Additional output switches:

```sh
taf-sage --parquet -f proteins.fasta -o parquet-out config.json run.mzML
taf-sage --annotate-matches -f proteins.fasta -o fragments-out config.json run.mzML
taf-sage --write-pin -f proteins.fasta -o pin-out config.json run.mzML
```

`--parquet` replaces the primary TSV with `results.sage.parquet`; reporter-ion
values are nested in that primary Parquet file, while LFQ uses `lfq.parquet`.
`--annotate-matches` writes `matched_fragments.sage.tsv` or `.parquet`. `--write-pin` adds
`results.sage.pin` for downstream Percolator or Mokapot-compatible workflows.
Sage prints the resolved JSON parameters to stdout and progress/log messages to
stderr; redirect them when a clean terminal or separate run log is desired.

## Technical Details

Release: [v0.14.7-r1](https://github.com/taffish/sage/tree/v0.14.7-r1) · [Package manifest](https://github.com/taffish/sage/blob/e03d1e37bfc38e818284986296386127a8563560/taffish.toml) · Image: `ghcr.io/taffish/sage:0.14.7-r1`

<details>
<summary>Package overview</summary>

TAFFISH app for [Sage](https://github.com/lazear/sage), a fast proteomics
database search engine with built-in PSM rescoring and quantification support.

</details>

<details>
<summary>Package Identity</summary>

| Field | Value |
| --- | --- |
| name | `sage` |
| command | `taf-sage` |
| kind | `tool` |
| TAFFISH version | `0.14.7-r1` |
| container image | `ghcr.io/taffish/sage:0.14.7-r1` |
| TAFFISH app license | `Apache-2.0` |
| upstream release | `v0.14.7` |
| upstream commit | `99407db6e3754b31a9b88b7316a0aee67293c93f` |
| upstream license | `MIT` |
| runtime version | `sage 0.14.6` |
| native platforms | `linux/amd64`, `linux/arm64` |

The runtime-version difference is upstream behavior, not a repackaging typo.
The official `v0.14.7` source manifests and Linux release binaries retain the
crate version `0.14.6`, so `sage --version` prints `sage 0.14.6`. The package,
source, release asset, changelog, and upstream metadata are pinned to
`v0.14.7`; smoke checks both identities explicitly.

</details>

<details>
<summary>Installation notes and alternatives</summary>

```sh
taf update
taf install sage
```

Show TAFFISH wrapper metadata or the real upstream interface:

```sh
taf-sage --help
taf-sage --version
taf-sage -- --help
taf-sage -- --version
```

</details>

<details>
<summary>What Is Included</summary>

The image installs the official Sage `v0.14.7` Linux musl binary selected by
Docker `TARGETARCH`:

- x86_64 asset SHA-256:
  `7d7ea76e40a1f300dd2e01a68763a0e192a61f9fa7e6466c43961435861d17fe`
- aarch64 asset SHA-256:
  `a087fd82acc720157dbda6dc46afb36cec759908c0dd906d3c68b6898e4add5d`
- source archive SHA-256:
  `894b59429a67dc22592fc65fca547ee6d67f8bada71d09f7c1a81524b65fe6da`

The release asset is checksum-verified before extraction. Debug information is
stripped without changing the program interface, and the resulting binary
checksum is recorded per architecture. Upstream README, documentation,
changelog, MIT license, immutable source identity, and tiny test fixtures are
kept under `/opt/sage/share/`.

The final image uses a digest-pinned Alpine base. Sage is statically linked;
CA certificates are retained because the upstream binary can intentionally
read from or write to AWS S3. No Python, R, Java, ProteoWizard, Percolator,
database downloader, or external search helper is required by the Sage CLI.

</details>

<details>
<summary>Configuration</summary>

The JSON file defines the digest/search space and tolerances. A minimal shape
is:

```json
{
  "database": {
    "enzyme": {"cleave_at": "KR", "restrict": "P", "missed_cleavages": 2},
    "static_mods": {"C": 57.0216},
    "decoy_tag": "rev_",
    "generate_decoys": true
  },
  "precursor_tol": {"ppm": [-20, 20]},
  "fragment_tol": {"ppm": [-10, 10]},
  "isotope_errors": [-1, 3]
}
```

For production searches, choose enzyme, modifications, tolerances, charge
range, decoy policy, FDR, quantification, and wide-window settings for the
instrument and experimental design. See the
[upstream configuration documentation](https://sage-docs.vercel.app/docs).

</details>

<details>
<summary>Telemetry and Network Boundary</summary>

Upstream Sage normally posts aggregate run telemetry after a completed search.
It includes the Sage version, database/index sizes, file count, runtime,
quantification flags, operating-system name, memory, and CPU count. The normal
`taf-sage ...` path prepends upstream's official disable-telemetry flag, so
local file searches do not need network access and do not send telemetry.

Every `taf-sage` analysis path uses this privacy default. There is no wrapper
route that silently restores upstream telemetry; all Sage analysis options and
position arguments are still passed through unchanged.

S3 input and output are separate, intentional network features. Sage accepts
`s3://bucket/key` paths for configuration, FASTA, mzML/MGF spectra, or output
and uses the AWS SDK credential chain; Bruker TDF remains a local dataset path.
Network access, DNS, CA trust, credentials, IAM
permissions, region configuration, and backend environment forwarding are the
operator's responsibility. Offline smoke does not contact S3 or telemetry.

</details>

<details>
<summary>Resources and Platform</summary>

The official release provides native static Linux binaries for both declared
platforms. No amd64 emulation is required on a Linux arm64 host.

Sage uses CPU parallelism and holds the peptide/fragment index plus spectrum
batches in memory. Resource needs scale with FASTA size, digestion rules,
modifications, precursor window, input count, and quantification settings.
Set `--batch-size` explicitly for predictable memory use. In particular, use
`--batch-size 1` when the container is restricted to one visible CPU; the
upstream default is half the detected CPU count and can evaluate to zero in a
single-CPU environment.

</details>

<details>
<summary>Boundaries</summary>

- This is the Sage CLI, not SearchGUI, PeptideShaker, ProteoWizard, Percolator,
  Mokapot, a spectrum converter, or a complete proteomics workflow.
- User FASTA databases, decoy policy, mzML/MGF/TDF data, AWS credentials, and
  production configuration are not bundled.
- Internal decoy generation is supported, but the appropriate FDR strategy and
  database composition remain scientific user decisions.
- Parquet was labelled unstable by this upstream release; consumers should pin
  schema expectations and validate them before long-term use.
- Tiny smoke data checks execution and output structure, not identification
  sensitivity, FDR validity, LFQ/TMT accuracy, DIA design, or a complete
  instrument/vendor compatibility matrix.

</details>

<details>
<summary>Testing</summary>

Eight independent offline smoke modes cover exact package/runtime provenance,
the top-level interface, a real upstream mzML/FASTA search, gzipped mzML, a
case-sensitive uppercase MGF path, Parquet magic/output, matched-fragment TSV,
and Percolator PIN output. Each real path builds a peptide/fragment index,
searches a spectrum, and asserts the known peptide and protein.

Build-time checks are deliberately lighter: exact runtime version, ordinary
help, and immutable provenance. Full data paths run in fresh target-platform
containers so arm64 QEMU builds do not depend on timing, terminal rendering,
or full scientific execution during the Dockerfile stage.

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT.

TAFFISH app packaging is Apache-2.0. Sage is MIT licensed; the upstream license
is retained in the image.

When using Sage in scientific work, cite:

> Lazear M. Sage: An Open-Source Tool for Fast Proteomics Searching and
> Quantification at Scale. *Journal of Proteome Research* (2023).
> DOI: [10.1021/acs.jproteome.3c00486](https://doi.org/10.1021/acs.jproteome.3c00486)

Upstream release: <https://github.com/lazear/sage/releases/tag/v0.14.7>

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
