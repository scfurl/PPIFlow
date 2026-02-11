#!/usr/bin/env bash
# Load PPIFlow environment.
# Usage: source load_ppiflow.sh

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  echo "ERROR: source this script: source load_ppiflow.sh"
  exit 1
fi

_ppiflow_die() {
  echo "ERROR: $*"
  return 1 2>/dev/null || exit 1
}

_load_module() {
  local name="$1"
  module load "${name}" >/dev/null 2>&1
}

if ! type module >/dev/null 2>&1; then
  source /etc/profile.d/modules.sh || _ppiflow_die "Failed to initialize environment modules"
fi

module purge

_load_module "CUDA/12.6.0" || _ppiflow_die "Failed to load CUDA/12.6.0"
_load_module "PyTorch/2.6.0-foss-2024a-CUDA-12.6.0" || _ppiflow_die "Failed to load PyTorch/2.6.0-foss-2024a-CUDA-12.6.0"
_load_module "HMMER/3.4-gompi-2024a" || _ppiflow_die "Failed to load HMMER/3.4-gompi-2024a (run: module spider HMMER)"
_load_module "MUSCLE/5.1.0-GCCcore-12.3.0" || _ppiflow_die "Failed to load MUSCLE/5.1.0-GCCcore-12.3.0"

source ~/.virtualenvs/ppiflow_env/bin/activate || _ppiflow_die "Failed to activate ~/.virtualenvs/ppiflow_env"

export PPIFLOW_ROOT=/fh/fast/furlan_s/user/sfurlan/software/PPIFlow-Pipeline
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-0}"

export PROTEINMPNN_REPO="${PPIFLOW_ROOT}/assets/external/ProteinMPNN"
export FLOWPACKER_REPO="${PPIFLOW_ROOT}/assets/external/flowpacker"
export AF3SCORE_REPO="${PPIFLOW_ROOT}/assets/external/AF3Score"
export DOCKQ_BIN="${PPIFLOW_ROOT}/assets/external/DockQ/DockQ.py"
export AF3SCORE_PYTHON="${HOME}/.virtualenvs/ppiflow_af3score/bin/python"

export ROSETTA_BIN=/fh/fast/furlan_s/grp/software/rosetta.binary.ubuntu.release-408/main/source/build/src/release/linux/5.4/64/x86/gcc/7/static/rosetta_scripts.static.linuxgccrelease
export ROSETTA_DB=/fh/fast/furlan_s/grp/software/rosetta.binary.ubuntu.release-408/main/database
export PATH="$(dirname "${ROSETTA_BIN}"):${PATH}"

command -v hmmscan >/dev/null 2>&1 || _ppiflow_die "hmmscan not found on PATH after module load (run: module spider HMMER)"
command -v muscle >/dev/null 2>&1 || _ppiflow_die "muscle not found on PATH after module load"

if [[ ! -x "${ROSETTA_BIN}" ]]; then
  echo "WARNING: Rosetta binary not executable at ${ROSETTA_BIN}"
fi
if [[ ! -d "${ROSETTA_DB}" ]]; then
  echo "WARNING: Rosetta database not found at ${ROSETTA_DB}"
fi

echo "PPIFlow environment loaded"
echo "PyTorch: $(python -c 'import torch; print(torch.__version__)')"
echo "CUDA available: $(python -c 'import torch; print(torch.cuda.is_available())')"
echo "hmmscan: $(command -v hmmscan)"
echo "muscle: $(command -v muscle)"
echo "Rosetta: ${ROSETTA_BIN}"
