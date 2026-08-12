sage 0.14.7-r1

Sage proteomics database searching and quantification runtime.
The default command is sage with upstream telemetry disabled.

Usage:
  taf-sage --help
  taf-sage --version
  taf-sage -- --help
  taf-sage [SAGE OPTIONS] config.json [spectra ...]

Required inputs:
  config.json        Search, digestion, tolerance, modification, and quant settings.
  protein FASTA      Set database.fasta in JSON or override it with -f/--fasta.
  spectra            Set mzml_paths in JSON or list paths after the config file.

First search:
  taf-sage --batch-size 4 \
    -f proteins.fasta \
    -o sage-results \
    config.json \
    sample1.mzML sample2.mzML.gz

MGF search:
  taf-sage --batch-size 2 \
    -f proteins.fasta -o mgf-results \
    config.json spectra.MGF

Common Sage options:
  -f, --fasta FILE             Override database.fasta from the JSON file.
  -o, --output_directory DIR   Create/use the result directory.
      --batch-size N           Number of spectrum files searched per batch.
      --parquet                Write primary/quant results as Parquet.
      --annotate-matches       Write matched fragment ions.
      --write-pin              Add Percolator-compatible results.sage.pin.

Inputs:
  Local mzML, mzML.gz, MGF, MGF.gz, and Bruker .d/.tdf/.tdf_bin paths are
  recognized by upstream Sage. Preserve complete Bruker dataset layouts.
  CLI FASTA, spectra, and output paths override matching JSON values.

Outputs:
  results.sage.tsv       PSM table in normal mode.
  results.sage.parquet   Primary table with --parquet.
  results.json           Resolved parameters, paths, and runtime version.
  tmt.tsv                 Isobaric output in TSV mode; nested in primary Parquet.
  lfq.tsv / lfq.parquet  Conditional label-free quantification output.
  matched_fragments.*    Created by --annotate-matches.
  results.sage.pin       Created by --write-pin.

  Sage also prints resolved JSON to stdout and logs/progress to stderr.
  Use a dedicated output directory; standard Sage filenames may be replaced.

Telemetry and network:
  Normal "taf-sage ..." runs add Sage's official disable-telemetry option.
  Local searches therefore need no network and send no run telemetry.
  Automatic command mode is disabled so a first-position config.json is not
  mistaken for an executable; every taf-sage analysis keeps telemetry off.

  Upstream S3 config, FASTA, mzML/MGF, and output paths remain available;
  Bruker TDF stays local. S3 requires
  network access plus AWS credentials, region, IAM permissions, and backend
  environment forwarding. These are not configured by this app.

Resources:
  Sage uses multiple CPUs and builds an in-memory peptide/fragment index.
  Memory depends on FASTA size, digestion/modifications, search window, and
  input batches. Set --batch-size explicitly for predictable use. When only
  one CPU is visible, use --batch-size 1 to avoid upstream's zero default.

Version note:
  This package is the official upstream v0.14.7 release. Its source manifests
  and binaries still report "sage 0.14.6"; this upstream mismatch is expected.

Platform and contents:
  Native linux/amd64 and linux/arm64 images use official static musl binaries.
  The runtime includes Sage, CA certificates, license/docs, and tiny smoke data.
  It does not include ProteoWizard, Percolator, Mokapot, SearchGUI, databases,
  spectrum conversion, or a complete proteomics workflow.

Boundaries:
  Parquet is marked unstable by this upstream release. Smoke checks local
  mzML/MGF search and output structure, not production FDR, LFQ/TMT accuracy,
  DIA design, Bruker datasets, S3, or every vendor/instrument combination.

Upstream:
  https://github.com/lazear/sage
  https://github.com/lazear/sage/releases/tag/v0.14.7
  https://sage-docs.vercel.app/docs
  DOI: 10.1021/acs.jproteome.3c00486
