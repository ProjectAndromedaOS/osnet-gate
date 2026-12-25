<!--
CDDL HEADER START

The contents of this file are subject to the terms of the
Common Development and Distribution License (the "License").
You may not use this file except in compliance with the License.

You can obtain a copy of the license at usr/src/OPENSOLARIS.LICENSE
or http://www.opensolaris.org/os/licensing.
See the License for the specific language governing permissions
and limitations under the License.

When distributing Covered Code, include this CDDL HEADER in each
file and include the License file at usr/src/OPENSOLARIS.LICENSE.
If applicable, add the following below this CDDL HEADER, with the
fields enclosed by brackets "[]" replaced with your own identifying
information: Portions Copyright [yyyy] [name of copyright owner]

CDDL HEADER END

Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
-->

# usr/src/contrib/llvm/andromeda

This directory is Andromeda-owned. Everything else under
`usr/src/contrib/llvm` is a selective import of the upstream LLVM project.
The import is byte-identical to upstream except for the files that
`patches/` modifies. The selection procedure treats this directory as owned
content: it never selects, removes or checksums it as upstream material.

- `UPSTREAM`: upstream release, tag, commit, archive and signature identity
- `IMPORT`: ratified composition, procedure, manifest checksums, modified files
- `scripts/`: import, selection and TableGen-rule derivation procedures
- `patches/series`: downstream patches, in application order
- `patches/lld/`: LLD patches (ELF-only linker)
- `patches/llvm/`, `patches/clang/`: the Andromeda target (target triple,
  Clang target and driver toolchain)
- `patches/SHA256SUMS`: checksums of the patch files

## Reconstructing the tree

The maintained tree can be reproduced from the upstream archive named in
`UPSTREAM`:

    sh scripts/reduce.sh /path/to/llvm-project-llvmorg-23.1.8.zip OUTDIR

Without `--apply` this only writes the inventory, the CMake graph and the
selection manifests to `OUTDIR`, which must lie outside the source tree.
Compare their SHA-256 digests with the values recorded in `IMPORT`.

    sh scripts/reduce.sh /path/to/llvm-project-llvmorg-23.1.8.zip OUTDIR --apply

With `--apply` it also does the following to `usr/src/contrib/llvm`:

- removes every path that the selection excludes;
- restores retained files from the verified archive;
- applies `patches/series` through `scripts/apply-patches.sh`.

Running it again on a reconstructed tree changes nothing.

`scripts/reduce.sh` refuses an archive or an inventory whose SHA-256 does not
match the pinned value. Nothing here touches Git. The procedures read and
write plain files and never stage, commit or hash objects into a repository.

## Selection policy

`scripts/select.py` keeps the following:

- the CMake closure of `scripts/closure-roots` for the targets in `IMPORT`;
- the TableGen inputs of that closure;
- the license, build-support and header material the closure needs.

It excludes upstream test suites, documentation and unrelated projects. It
also excludes the LLD backends other than ELF (COFF, MinGW, Mach-O and
WebAssembly) and the WindowsManifest library that only the COFF linker uses.
The development tools named in `DEV_TOOLS` (all of `clang-tools-extra`,
`clang-format`, `scan-build` and `scan-view`) are excluded by owner
decision, together with the libraries only they needed. OpenMP is not
imported until it is built.

A file found missing during compilation is restored singly, through
`FORCE_RETAIN` in `scripts/select.py`, with a recorded justification. An
excluded project is never restored as a whole.

## TableGen rules

`scripts/tblgen_rules.py` derives the TableGen rules of the retained
configuration from the upstream `CMakeLists.txt` declarations. It writes them
as the bmake description `usr/src/tools/llvm/components/tablegen.mk`, which
the host-tool build in `usr/src/tools/llvm` reads. Rerun it and review the
difference on every LLVM update. The script only reads CMake files; it never
runs CMake.

## Compiler and toolchain components

`scripts/components.py` derives the components of the host clang compiler
and of the other toolchain products from the same `CMakeLists.txt`
declarations of LLVM, Clang and LLD: every library and program, its
sources, include directories, definitions, TableGen dependencies, its
links, and the link closure of each root
for the retained code-generation targets. The LLD backends excluded by the
import (`IMPORT` `lld_excluded`) are dropped from the links and recorded.
It writes the bmake description `compiler.mk` or `toolchain.mk` and the
closure into an output directory:

    C=usr/src/tools/llvm/components
    python3 scripts/components.py -l $C usr/src/contrib/llvm OUTDIR clang
    python3 scripts/components.py -l $C -o toolchain \
        usr/src/contrib/llvm OUTDIR \
        $(grep -v -e '^#' -e '^$' $C/toolchain.roots)

Review the difference against the description in
`usr/src/tools/llvm/components`, then replace that file. Every `if()` the
script cannot decide is listed in `OUTDIR/unresolved.tsv`; review it as
well. The tests in `usr/src/tools/llvm/tests/run-tests.sh` check that the
descriptions are what the scripts derive. Like `tblgen_rules.py`, the
script never runs CMake. Both scripts write the descriptions with
`scripts/mkdesc.py`, which defines their format.

## Updating LLVM

1. Verify the new release signature and archive digest. Record them in
   `UPSTREAM`.
2. Update the pinned digests in `scripts/reduce.sh` and run it without
   `--apply`. Review the new manifests and the include findings.
3. Refresh or drop each patch in `patches/series` and update
   `patches/SHA256SUMS`. Update the `modified` records in `IMPORT`.
4. Regenerate `usr/src/tools/llvm/components/tablegen.mk`,
   `usr/src/tools/llvm/components/compiler.mk` and
   `usr/src/tools/llvm/components/toolchain.mk`, and review the
   hand-written bootstrap descriptions. Rebuild and test with
   `usr/src/tools/llvm/tests/run-tests.sh`,
   `usr/src/tools/llvm/tests/compiler-tests.sh` and
   `usr/src/tools/llvm/tests/toolchain-tests.sh`.

## License

The upstream files are under the Apache License v2.0 with LLVM Exceptions; see
`../LICENSE.TXT` and the per-project license files. The patches are derived from
those files and carry the same license.
