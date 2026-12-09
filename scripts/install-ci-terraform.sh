#!/usr/bin/env bash
set -euo pipefail

version="${1:?usage: install-ci-terraform.sh VERSION DESTINATION}"
destination="${2:?provide a destination directory}"

# SHA-256 values come from sources retained before HCSEC-2026-64.
# 1.4.7: https://github.com/pantsbuild/pants/blob/42fea5273f13fc06fef4a35648f9309f27e052e7/src/python/pants/backend/terraform/tool.py
# 1.17.2: existing Runner CI pin and the retained November ARM64 formula.
case "$(uname -s):$(uname -m):$version" in
  Linux:x86_64:1.4.7)
    architecture=amd64
    sha256=247c75658065b8691e19455f79969f583029f905a37026489f22c56a8830b8b2
    ;;
  Linux:aarch64:1.4.7)
    architecture=arm64
    sha256=5f8a31bbb391b2044e992975290d8fb1bf4f7996c84a40c91ea521b9cb0b5791
    ;;
  Linux:x86_64:1.17.2)
    architecture=amd64
    sha256=e6f16b2f0b137ee5729caa8c4e79a3bae4ee261acd198a1fcfa8584a6296605b
    ;;
  Linux:aarch64:1.17.2)
    architecture=arm64
    sha256=858e08c181a76b6b223e8c767a8e983922eebe2d062db949a2de66ce040c368c
    ;;
  *)
    printf 'No reviewed Terraform archive for this platform and version %s\n' "$version" >&2
    exit 1
    ;;
esac

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
archive="$scratch/terraform.zip"
curl --disable --proto '=https' --tlsv1.2 --fail --silent --show-error \
  --retry 3 --retry-max-time 120 --max-time 60 \
  "https://releases.hashicorp.com/terraform/$version/terraform_${version}_linux_${architecture}.zip" \
  --output "$archive"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check --strict
unzip -p "$archive" terraform > "$scratch/terraform"
install -D -m 0755 "$scratch/terraform" "$destination/terraform"
