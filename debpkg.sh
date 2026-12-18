#!/usr/bin/env bash
###############################################################################
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# libmodbus-e2e - Fork of the libmodbus library.
# Copyright (c) End 2 End Technologies LLC, 2025-2026. All rights reserved.
#
# debpkg.sh
#
# Build Debian package.
###############################################################################

set -eo pipefail

# DEB packaging tutorials:
# https://john-tucker.medium.com/debian-packaging-by-example-118c18f5dbfe
# https://www.boniface.me/posts/debian-packaging-101/

# Get script directory
# See https://stackoverflow.com/a/246128/1540501
_s="${BASH_SOURCE[0]}"
while [[ -L "${_s}" ]]; do
  _script_dir=$( cd -P "$( dirname "${_s}" )" >/dev/null 2>&1 && pwd )
  _s=$(readlink "${_s}")
  [[ "${_s}" != /* ]] && _s="${_script_dir}/${_s}"
done
_script_dir=$( cd -P "$( dirname "${_s}" )" >/dev/null 2>&1 && pwd )
_script_file=$(basename "$0")

# Constants
_tag_pattern="(debian/vX.Y.Z-D)"

_commit=""
_tag=""
_special_tag=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --latest|--current)
      _special_tag="$1"
      shift
      ;;

    -h|--help)
      echo "Usage: $0 [options] [PACKAGE_VERSION_TAG]"
      echo "Build Debian packages."
      echo ""
      echo "Parameters:"
      echo "PACKAGE_VERSION_TAG   The package version tag."
      echo ""
      echo "Options:"
      echo "  --current    Use current commit (VERSION_TAG is ignored, if specified)"
      echo "  --latest     Use latest version tag (VERSION_TAG is ignored, if specified)"
      echo "  -h, --help   Show this help message and exit"
      exit 0
      ;;

    -*)
      echo "$0: unknown option: $1" >&2
      exit 1
      ;;

    *)
      _tag="$1"
      break
      ;;
  esac
done

# Check that version tag is specified
if [[ -z "${_tag}" && -z "${_special_tag}" ]]; then
  echo "$0: version not specified." >&2
  echo "Try '$0 --help' for more information."
  exit 1
fi

if [[ -n "${_tag}" ]]; then
  _t=$(echo "${_tag}" | grep -E '^debian/v')
  if [[ -z "${_t}" ]]; then
    echo "$0: PACKAGE_VERSION_TAG does not match required pattern ${_tag_pattern}."
    exit 1
  fi
  _t="${_t#debian/v}"
  echo "Tag version part: ${_t}"
  if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
    true
  else
    echo "$0: PACKAGE_VERSION_TAG does not match required pattern ${_tag_pattern}."
    exit 1
  fi
fi

if [[ -z "${_special_tag}" ]]; then

  # Collect release tags
  mapfile -t _tags < <( git tag | grep -E '^debian/v' )
  _rtags=()
  for _t in "${_tags[@]}"; do
    _t2="${_t#debian/v}"
    if [[ "${_t2}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _rtags+=("${_t}")
    fi
  done
  if [[ "${#_rtags[@]}" == 0 ]]; then
    echo "$0: there are no release tags." >&2
    exit 1
  fi

  # Check if version tag exists
  _exists=0
  for _t in "${_rtags[@]}"; do
    if [[ "${_tag}" == "${_t}" ]]; then
      _exists=1
      break
    fi
  done
  if [[ "${_exists}" == 0 ]]; then
    echo "$0: there is no release tag '${_tag}'." >&2
    exit 1
  fi

elif [[ "${_special_tag}" == "--current" ]]; then

  # Get current commit
  _commit=$(git rev-parse --short HEAD)

elif [[ "${_special_tag}" == "--latest" ]]; then

  # Collect release tags
  mapfile -t _rtags < <( git tag | grep -E '^debian/v' )
  _a=()
  for _t in "${_rtags[@]}"; do
    _t="${_t#debian/v}"
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _a+=("${_t}")
    fi
  done
  if [[ "${#_a[@]}" == 0 ]]; then
    echo "$0: there are no matching release tags ${_tag_pattern}." >&2
    exit 1
  fi

  # Find maximum major version
  _max_major=0
  for _t in "${_a[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _major="${BASH_REMATCH[1]}"
      if (( _major > _max_major )); then
        _max_major="${_major}"
      fi
    fi
  done

  # Filter tags according to maximum major version
  _b=()
  for _t in "${_a[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _major="${BASH_REMATCH[1]}"
      if (( _major == _max_major )); then
        _b+=("${_t}")
      fi
    fi
  done
  if [[ "${#_b[@]}" == 0 ]]; then
    echo "$0: there are no matching release tags ${_tag_pattern} after filtering by maximum major version." >&2
    exit 1
  fi

  # Find max minor version
  _max_minor=0
  for _t in "${_b[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _minor="${BASH_REMATCH[2]}"
      if (( _minor > _max_minor )); then
        _max_minor="${_minor}"
      fi
    fi
  done

  # Filter tags according to maximum minor version
  _a=()
  for _t in "${_b[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _minor="${BASH_REMATCH[2]}"
      if (( _minor == _max_minor )); then
        _a+=("${_t}")
      fi
    fi
  done
  if [[ "${#_a[@]}" == 0 ]]; then
    echo "$0: there are no matching release tags ${_tag_pattern} after filtering by maximum minor version." >&2
    exit 1
  fi

  # Find max patch version
  _max_patch=0
  for _t in "${_a[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _patch="${BASH_REMATCH[3]}"
      if (( _patch > _max_patch )); then
        _max_patch="${_patch}"
      fi
    fi
  done

  # Filter tags according to maximum patch version
  _b=()
  for _t in "${_a[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _patch="${BASH_REMATCH[3]}"
      if (( _patch == _max_patch )); then
        _b+=("${_t}")
      fi
    fi
  done
  if [[ "${#_b[@]}" == 0 ]]; then
    echo "$0: there are no matching release tags ${_tag_pattern} after filtering by maximum patch version." >&2
    exit 1
  fi

  # Find max debian version
  _max_debian_ver=0
  for _t in "${_b[@]}"; do
    if [[ "${_t}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\-([0-9A-Za-z]+)$ ]]; then
      _debian_ver="${BASH_REMATCH[4]}"
      if (( _debian_ver > _max_debian_ver )); then
        _max_debian_ver="${_debian_ver}"
      fi
    fi
  done

  # Reconstruct the tag
  _tag="debian/v${_major}.${_minor}.${_patch}-${_max_debian_ver}"

fi

if [[ -n "${_commit}" ]]; then
  echo "Commit: ${_commit}"
fi

if [[ -n "${_tag}" ]]; then
  echo "Tag: ${_tag}"
fi

_build_dir=""
function on_exit
{
  if [[ -n "${_build_dir}" && -d "${_build_dir}" ]]; then
    echo "Removing temporary directory..."
    rm -rf "${_build_dir}"
  fi
}
trap on_exit EXIT

_build_dir=$(mktemp -d --tmpdir libmodbus-e2e-pkg-XXXXXXXXXX)
echo "Build directory: ${_build_dir}"

echo "Getting system information..."
_os_id=$(cat /etc/os-release | grep -E ^ID= | cut -f2 -d=)
if [[ "${_os_id}" == "debian" || "${_os_id}" == "raspbian" ]]; then
  _os_id="deb"
fi
_os_ver=$(cat /etc/os-release | grep -E ^VERSION_ID= | cut -f2 -d=)
_os_ver="${_os_ver#\"}"
_os_ver="${_os_ver%\"}"
_os_codename=$(cat /etc/os-release | grep -E ^VERSION_CODENAME= | cut -f2 -d=)
_arch=$(dpkg --print-architecture)
echo "OS: ${_os_id} ${_os_ver} ${_os_codename} ${_arch}"


echo "Cloning repository..."
cd "${_build_dir}"
if [[ -n "${_commit}" ]]; then
  git clone https://github.com/End-2-End-Technologies-Inc/libmodbus-e2e.git
  cd libmodbus-e2e
  echo "Requested commit hash: ${_commit}"
  git checkout "${_commit}"
  _commit=$(git rev-parse --short HEAD)
  echo "Amended commit hash: ${_commit}"
  _ts_now=$(date -u +"%Y%m%d%H%M%S")
  _major=$(grep m4_define configure.ac | grep libmodbus_e2e_version_major | sed -n 's/.*\[\([^]]*\)\].*\[\([^]]*\)\].*/\2/p')
  _minor=$(grep m4_define configure.ac | grep libmodbus_e2e_version_minor | sed -n 's/.*\[\([^]]*\)\].*\[\([^]]*\)\].*/\2/p')
  _patch=$(grep m4_define configure.ac | grep libmodbus_e2e_version_micro | sed -n 's/.*\[\([^]]*\)\].*\[\([^]]*\)\].*/\2/p')
  # Follow convention described here: https://wiki.debian.org/Versioning
  _version="${_major}.${_minor}.${_patch}~git${_ts_now}.${_commit}-1"
  mv -f debian/changelog debian/changelog.original
  echo "libmodbus-e2e (${_version}) unstable; urgency=medium" >debian/changelog
  echo "" >>debian/changelog
  echo "  * Intermediate build." >>debian/changelog
  echo "" >>debian/changelog
  _dt=$(date -u -R)
  echo " -- End 2 End Technologies <support@e2etechinc.com>  ${_dt}" >>debian/changelog
  echo "" >>debian/changelog
  cat debian/changelog.original >>debian/changelog
  rm -f debian/changelog.original
  echo "==============================================="
  echo "VERSION: ${_version}"
  echo "==============================================="
else
  git clone https://github.com/End-2-End-Technologies-Inc/libmodbus-e2e.git --branch "${_tag}" --depth 1
  _version="${_tag#debian/v}"
  cd libmodbus-e2e
  if [[ ! -d debian ]]; then
    echo "$0: missing 'debian' directory at the tag or branch '${_tag}'."
    exit 1
  fi

  echo "Parsing changelog..."
  _last_rev=$(head -n1 debian/changelog)
  _pkg=$(echo "${_last_rev}" | cut -f1 -d' ')
  _ver=$(echo "${_last_rev}" | cut -f2 -d' ')
  _ver="${_ver#(}"
  _ver="${_ver%)}"
  _urgency=$(echo "${_last_rev}" | cut -f4 -d' ')

  echo "Parsing package version..."
  _v1=$(echo "${_ver}" | cut -f1 -d-)
  _v2=$(echo "${_ver}" | cut -f2 -d- -s)
  if [[ -z "${_v2}" ]]; then
    _v2=1
    _v3=1
  else
    _v3=$(echo "${_ver}" | cut -f3 -d- -s)
  fi
  if [[ -z "${_v3}" ]]; then
    _v3=1
  fi

  echo "Updating changelog..."
  tail -n +2 debian/changelog >debian/changelog.original
  # See https://www.debian.org/doc/debian-policy/ch-controlfields.html#special-version-conventions
  # "Stable updates"
  if [[ "${_v3}" == 1 ]]; then
    _ending_sep="~"
  else
    _ending_sep="+"
  fi
  _ver="${_v1}-${_v2}${_ending_sep}${_os_id}${_os_ver}u${_v3}"
  echo "==============================================="
  echo "v1=[${_v1}]"
  echo "v2=[${_v2}]"
  echo "v3=[${_v3}]"
  echo "VERSION: ${_ver}"
  echo "==============================================="
  echo "${_pkg} (${_ver}) ${_os_codename}; ${_urgency}" >debian/changelog
  cat debian/changelog.original >>debian/changelog
  rm -f debian/changelog.original
fi

echo ""
echo "Building package..."

autoreconf -i
fakeroot debian/rules binary
echo ""
echo "Packages built."
cd ..
ls -la

echo ""
echo "Copying package files..."
_ts=$(date -u +%Y%m%d-%H%M%S)
_target_dir="$HOME/Packages/libmodus-e2e-${_v1}-${_os_id}-${_os_ver}-${_arch}-${_ts}"
mkdir -p "${_target_dir}"
if find . -maxdepth 1 -name '*.deb' | grep -q .; then
  _main_pkg_begin="libmodbus-e2e0"
  _main_pkg_base=$(find . -maxdepth 1 -name '*.deb' | grep "${_main_pkg_begin}" | grep -v dbgsym | sed 's|\./||g' | sed 's|\.deb||g')
  if [[ -z "${_main_pkg_base}" ]]; then
    echo "$0: Main package (containing with ${_main_pkg_begin}) not found." >&2
    exit 1
  fi
  _cs_file="${_main_pkg_base}.sha256"
  sha256sum *.deb > "${_main_pkg_base}.sha256"
  cp -fv *.deb "${_target_dir}"
else
  echo "$0: No DEB files generated!" >&2
  exit 1
fi
if find . -maxdepth 1 -name '*.ddeb' | grep -q .; then
  sha256sum *.ddeb >> "${_main_pkg_base}.sha256"
  cp -fv *.ddeb "${_target_dir}"
fi
cp -f "${_main_pkg_base}.sha256" "${_target_dir}"

echo ""
echo "Done."
