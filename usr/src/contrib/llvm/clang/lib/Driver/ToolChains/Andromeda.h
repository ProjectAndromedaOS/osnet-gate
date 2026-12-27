//===--- Andromeda.h - Andromeda ToolChain Implementations ------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_CLANG_LIB_DRIVER_TOOLCHAINS_ANDROMEDA_H
#define LLVM_CLANG_LIB_DRIVER_TOOLCHAINS_ANDROMEDA_H

#include "Gnu.h"
#include "clang/Driver/Tool.h"
#include "clang/Driver/ToolChain.h"

namespace clang {
namespace driver {
namespace tools {
namespace andromeda {

/// The link editor of Andromeda: LLD, with GNU-style options.
class LLVM_LIBRARY_VISIBILITY Linker final : public Tool {
public:
  Linker(const ToolChain &TC) : Tool("andromeda::Linker", "linker", TC) {}

  bool hasIntegratedCPP() const override { return false; }
  bool isLinkJob() const override { return true; }

  void ConstructJob(Compilation &C, const JobAction &JA,
                    const InputInfo &Output, const InputInfoList &Inputs,
                    const llvm::opt::ArgList &TCArgs,
                    const char *LinkingOutput) const override;
};

} // end namespace andromeda
} // end namespace tools

namespace toolchains {

/// Andromeda: the compiler, integrated assembler and linker of the SDK,
/// with the headers, startup objects and link-time libraries
/// of the SDK (SYSROOT/usr/sdk/include, SYSROOT/usr/sdk/lib/ARCHDIR).
/// No GCC installation is used.
class LLVM_LIBRARY_VISIBILITY Andromeda final : public Generic_ELF {
  const std::string LinkerPath;

public:
  Andromeda(const Driver &D, const llvm::Triple &Triple,
            const llvm::opt::ArgList &Args);

  /// The library directory of the target: amd64 for x86_64 (the LP64
  /// library directory of the system), the architecture name otherwise.
  static llvm::StringRef getArchDir(const llvm::Triple &Triple);

  const char *getDefaultLinker() const override { return LinkerPath.c_str(); }

  bool HasNativeLLVMSupport() const override { return true; }
  bool IsIntegratedAssemblerDefault() const override { return true; }
  bool isPICDefault() const override { return false; }
  bool isPIEDefault(const llvm::opt::ArgList &) const override {
    return false;
  }

  RuntimeLibType GetDefaultRuntimeLibType() const override {
    return ToolChain::RLT_CompilerRT;
  }
  UnwindLibType GetDefaultUnwindLibType() const override {
    return ToolChain::UNW_None;
  }
  CXXStdlibType GetDefaultCXXStdlibType() const override {
    return ToolChain::CST_Libcxx;
  }
  const char *getDefaultLinker() const override { return "ld.lld"; }
  std::string getDynamicLinker(const llvm::opt::ArgList &Args) const override;

  void
  AddClangSystemIncludeArgs(const llvm::opt::ArgList &DriverArgs,
                            llvm::opt::ArgStringList &CC1Args) const override;
  void addLibCxxIncludePaths(const llvm::opt::ArgList &DriverArgs,
                             llvm::opt::ArgStringList &CC1Args) const override;
  void AddCXXStdlibLibArgs(const llvm::opt::ArgList &Args,
                           llvm::opt::ArgStringList &CmdArgs) const override;

protected:
  Tool *buildLinker() const override;
};

} // end namespace toolchains
} // end namespace driver
} // end namespace clang

#endif // LLVM_CLANG_LIB_DRIVER_TOOLCHAINS_ANDROMEDA_H
