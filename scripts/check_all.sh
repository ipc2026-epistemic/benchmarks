#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BENCHMARKS_DIR="${SCRIPT_DIR}/.."
PLANK_EXEC="${BENCHMARKS_DIR}/../../plank/cmake-build-debug/plank"

ACTION=""
if [ $# -ge 1 ]; then
  case "$1" in
    -p|--parse)
      ACTION="parse"
      ;;
    -g|--ground)
      ACTION="ground"
      ;;
    *)
      exit 0
      ;;
  esac
else
  exit 0
fi

if [ ! -x "${PLANK_EXEC}" ]; then
  echo "Plank executable not found or not executable: ${PLANK_EXEC}" >&2
  exit 1
fi

for level in 1-basic 2-intermediate 3-hard; do
  case "${level}" in
    1-basic)
      library_name="basic.epddl"
      ;;
    2-intermediate)
      library_name="intermediate.epddl"
      ;;
    3-hard)
      library_name="hard.epddl"
      ;;
    *)
      continue
      ;;
  esac

  level_dir="${BENCHMARKS_DIR}/${level}"
  library_path="${level_dir}/${library_name}"

  if [ ! -f "${library_path}" ]; then
    echo "Library not found: ${library_path}" >&2
    continue
  fi

  for domain_dir in "${level_dir}"/*/; do
    if [ ! -d "${domain_dir}" ]; then
      continue
    fi

    domain_file="${domain_dir}domain.epddl"
    problems_dir="${domain_dir}problems"

    if [ ! -f "${domain_file}" ] || [ ! -d "${problems_dir}" ]; then
      continue
    fi

    for problem_file in "${problems_dir}"/*.epddl; do
      if [ ! -f "${problem_file}" ]; then
        continue
      fi

      echo "Running ${ACTION} =${library_path}, domain=${domain_file}, problem=${problem_file}"
      "${PLANK_EXEC}" "${ACTION}" -d "${domain_file}" -p "${problem_file}" -l "${library_path}"
    done
  done
done
