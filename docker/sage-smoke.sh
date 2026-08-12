#!/bin/sh
set -eu

mode=${1:-}
work=${2:-}

if [ -z "${mode}" ] || [ -z "${work}" ]; then
  echo "usage: sage-smoke MODE WORKDIR" >&2
  exit 2
fi

root=/opt/sage/share/testdata
config=${root}/smoke-config.json
fasta=${root}/Q99536.fasta
mzml=${root}/LQSRPAAPPAPGPGQLTLR.mzML
mgf=${root}/CaseSensitive/Fixture.MGF
telemetry_flag=--disable-telemetry-i-dont-want-to-improve-sage

prepare_work() {
  rm -rf "${work}"
  mkdir -p "${work}/out"
}

assert_search_tsv() {
  result=$1
  test -s "${result}"
  awk -F '\t' '
    NR == 1 && $1 == "psm_id" && $2 == "peptide" { header = 1 }
    NR > 1 && $2 == "LQSRPAAPPAPGPGQLTLR" && $3 == "sp|Q99536|VAT1_HUMAN" && $28 >= 20 { hit = 1 }
    END { exit !(header && hit) }
  ' "${result}"
}

assert_results_json() {
  result=$1
  test -s "${result}"
  grep -F '"version": "0.14.6"' "${result}" >/dev/null
  grep -F '"generate_decoys": true' "${result}" >/dev/null
}

case "${mode}" in
  buildtime)
    prepare_work
    sage --version 2>&1 | grep -Fx 'sage 0.14.6' >/dev/null
    sage --help 2>&1 | grep -F -- '--disable-telemetry-i-dont-want-to-improve-sage' >/dev/null
    grep -Fx 'upstream_tag=v0.14.7' /opt/sage/share/provenance/source.txt >/dev/null
    grep -Fx 'runtime_version=0.14.6' /opt/sage/share/provenance/source.txt >/dev/null
    rm -rf "${work}"
    ;;
  identity)
    prepare_work
    sage --version 2>&1 | grep -Fx 'sage 0.14.6' >/dev/null
    grep -Fx 'upstream_commit=99407db6e3754b31a9b88b7316a0aee67293c93f' \
      /opt/sage/share/provenance/source.txt >/dev/null
    grep -Fx 'source_sha256=894b59429a67dc22592fc65fca547ee6d67f8bada71d09f7c1a81524b65fe6da' \
      /opt/sage/share/provenance/source.txt >/dev/null
    binary_sha=$(sha256sum /usr/local/bin/sage | awk '{print $1}')
    grep -Fx "runtime_binary_sha256=${binary_sha}" \
      /opt/sage/share/provenance/source.txt >/dev/null
    test -s /opt/sage/share/licenses/sage/LICENSE
    test -s /opt/sage/share/doc/sage/README.md
    rm -rf "${work}"
    ;;
  interfaces)
    prepare_work
    sage --help >"${work}/help.txt" 2>&1
    grep -F 'Usage: sage [OPTIONS] <parameters> [mzml_paths]...' "${work}/help.txt" >/dev/null
    grep -F -- '--fasta <fasta>' "${work}/help.txt" >/dev/null
    grep -F -- '--output_directory <output_directory>' "${work}/help.txt" >/dev/null
    grep -F -- '--parquet' "${work}/help.txt" >/dev/null
    grep -F -- '--annotate-matches' "${work}/help.txt" >/dev/null
    grep -F -- '--write-pin' "${work}/help.txt" >/dev/null
    grep -F -- '--disable-telemetry-i-dont-want-to-improve-sage' "${work}/help.txt" >/dev/null
    rm -rf "${work}"
    ;;
  mzml)
    prepare_work
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 \
      -f "${fasta}" -o "${work}/out" "${config}" "${mzml}" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    assert_search_tsv "${work}/out/results.sage.tsv"
    assert_results_json "${work}/out/results.json"
    grep -F 'LQSRPAAPPAPGPGQLTLR.mzML' "${work}/out/results.json" >/dev/null
    rm -rf "${work}"
    ;;
  mgf-case)
    prepare_work
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 \
      -f "${fasta}" -o "${work}/out" "${config}" "${mgf}" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    assert_search_tsv "${work}/out/results.sage.tsv"
    assert_results_json "${work}/out/results.json"
    grep -F 'CaseSensitive/Fixture.MGF' "${work}/out/results.json" >/dev/null
    rm -rf "${work}"
    ;;
  gzip)
    prepare_work
    gzip -c "${mzml}" >"${work}/Fixture.mzML.gz"
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 \
      -f "${fasta}" -o "${work}/out" "${config}" "${work}/Fixture.mzML.gz" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    assert_search_tsv "${work}/out/results.sage.tsv"
    assert_results_json "${work}/out/results.json"
    grep -F 'Fixture.mzML.gz' "${work}/out/results.json" >/dev/null
    rm -rf "${work}"
    ;;
  parquet)
    prepare_work
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 --parquet \
      -f "${fasta}" -o "${work}/out" "${config}" "${mzml}" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    test -s "${work}/out/results.sage.parquet"
    magic=$(dd if="${work}/out/results.sage.parquet" bs=4 count=1 2>/dev/null)
    test "${magic}" = 'PAR1'
    assert_results_json "${work}/out/results.json"
    rm -rf "${work}"
    ;;
  annotate)
    prepare_work
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 --annotate-matches \
      -f "${fasta}" -o "${work}/out" "${config}" "${mzml}" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    assert_search_tsv "${work}/out/results.sage.tsv"
    test -s "${work}/out/matched_fragments.sage.tsv"
    grep -F 'fragment_type' "${work}/out/matched_fragments.sage.tsv" >/dev/null
    assert_results_json "${work}/out/results.json"
    rm -rf "${work}"
    ;;
  pin)
    prepare_work
    SAGE_LOG=error sage "${telemetry_flag}" --batch-size 1 --write-pin \
      -f "${fasta}" -o "${work}/out" "${config}" "${mzml}" \
      >"${work}/stdout.txt" 2>"${work}/stderr.txt"
    assert_search_tsv "${work}/out/results.sage.tsv"
    test -s "${work}/out/results.sage.pin"
    grep -F 'SpecId' "${work}/out/results.sage.pin" >/dev/null
    assert_results_json "${work}/out/results.json"
    rm -rf "${work}"
    ;;
  *)
    echo "unknown sage-smoke mode: ${mode}" >&2
    exit 2
    ;;
esac
