//===--- Andromeda.cpp - Andromeda ToolChain Implementations ----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
//
//===----------------------------------------------------------------------===//
//
// The Andromeda SDK (SYSROOT is empty natively, or --sysroot):
//   SYSROOT/usr/sdk/bin/ld           development linker
//   SYSROOT/usr/sdk/include          system headers
//   SYSROOT/usr/sdk/include/c++/v1   libc++ headers
//   SYSROOT/usr/sdk/lib/ARCHDIR      startup objects and link-time libraries
// The program interpreter is the runtime linker, /usr/lib/ARCHDIR/ld.so.1.
//
// The SDK provides static C++ runtimes and shared C and math libraries.
//
//===----------------------------------------------------------------------===//

#include "Andromeda.h"
#include "clang/Basic/LangStandard.h"
#include "clang/Driver/CommonArgs.h"
#include "clang/Driver/Compilation.h"
#include "clang/Driver/Driver.h"
#include "clang/Driver/DriverDiagnostic.h"
#include "clang/Options/Options.h"
#include "llvm/Option/ArgList.h"

using namespace clang::driver;
using namespace clang::driver::toolchains;
using namespace clang;
using namespace llvm::opt;

void tools::andromeda::Linker::ConstructJob(Compilation &C, const JobAction &JA,
                                            const InputInfo &Output,
                                            const InputInfoList &Inputs,
                                            const ArgList &Args,
                                            const char *LinkingOutput) const {
  const auto &TC = static_cast<const toolchains::Andromeda &>(getToolChain());
  const Driver &D = TC.getDriver();
  const bool IsShared = Args.hasArg(options::OPT_shared);
  const bool IsStatic = Args.hasArg(options::OPT_static);
  const bool IsRelocatable = Args.hasArg(options::OPT_r);
  const bool IsPIE = !IsShared && !IsStatic && !IsRelocatable &&
                     Args.hasFlag(options::OPT_pie, options::OPT_no_pie,
                                  TC.isPIEDefault(Args));
  const std::string Exec = TC.GetLinkerPath();
  const bool UseSDKLinker = Exec == TC.getDefaultLinker();
  const auto LTO = TC.getLTOMode(Args);
  ArgStringList CmdArgs;

  if (UseSDKLinker) {
    if (IsPIE)
      D.Diag(diag::err_drv_unsupported_opt_for_target)
          << "-pie" << TC.getTripleString();
    if (LTO != LTOK_None)
      D.Diag(diag::err_drv_unsupported_opt_for_target)
          << "-flto" << TC.getTripleString();

    // -YP replaces the link editor's host defaults when using a sysroot.
    if (!D.SysRoot.empty()) {
      const auto ArchDir = TC.getArchDir(TC.getTriple());
      CmdArgs.push_back(Args.MakeArgString(
          llvm::Twine("-YP,") + D.SysRoot + "/usr/sdk/lib/" + ArchDir + ":" +
          D.SysRoot + "/lib/" + ArchDir + ":" + D.SysRoot + "/usr/lib/" +
          ArchDir));
    }
  } else if (!D.SysRoot.empty()) {
    CmdArgs.push_back(Args.MakeArgString("--sysroot=" + D.SysRoot));
  }

  if (IsRelocatable) {
    CmdArgs.push_back("-r");
  } else {
    if (!UseSDKLinker) {
      // The runtime linker looks symbols up through the SysV hash table.
      CmdArgs.push_back("--hash-style=sysv");
      CmdArgs.push_back("--eh-frame-hdr");
    }
    if (IsStatic) {
      CmdArgs.push_back(UseSDKLinker ? "-dn" : "-static");
    } else {
      if (IsShared) {
        CmdArgs.push_back(UseSDKLinker ? "-G" : "-shared");
      } else {
        if (IsPIE && !UseSDKLinker)
          CmdArgs.push_back("-pie");
        CmdArgs.push_back(UseSDKLinker ? "-I" : "-dynamic-linker");
        CmdArgs.push_back(Args.MakeArgString(TC.getDynamicLinker(Args)));
      }
      if (Args.hasArg(options::OPT_rdynamic) && !UseSDKLinker)
        CmdArgs.push_back("-export-dynamic");
    }
  }
  // POSIX threads are part of libc.
  Args.ClaimAllArgs(options::OPT_pthread);
  Args.ClaimAllArgs(options::OPT_pthreads);

  assert((Output.isFilename() || Output.isNothing()) && "Invalid output.");
  if (Output.isFilename()) {
    CmdArgs.push_back("-o");
    CmdArgs.push_back(Output.getFilename());
  }

  const bool NoStdLib = Args.hasArg(options::OPT_nostdlib) || IsRelocatable;
  const bool StartFiles = !NoStdLib && !Args.hasArg(options::OPT_nostartfiles);
  const bool DefaultLibs =
      !NoStdLib && !Args.hasArg(options::OPT_nodefaultlibs);

  if (StartFiles) {
    if (!IsShared)
      CmdArgs.push_back(Args.MakeArgString(TC.GetFilePath("crt1.o")));
    CmdArgs.push_back(Args.MakeArgString(TC.GetFilePath("crti.o")));

    // The compilation environment of libc: values-Xc.o for a strict C
    // standard (-ansi, -std=cNN), values-Xa.o otherwise; values-xpg4.o
    // for C before C99, values-xpg6.o otherwise.
    const Arg *Std = Args.getLastArg(options::OPT_std_EQ, options::OPT_ansi);
    bool HaveAnsi = false;
    const LangStandard *LangStd = nullptr;
    if (Std) {
      HaveAnsi = Std->getOption().matches(options::OPT_ansi);
      if (!HaveAnsi)
        LangStd = LangStandard::getLangStandardForName(Std->getValue());
    }
    const char *ValuesX = "values-Xa.o";
    if (HaveAnsi || (LangStd && !LangStd->isGNUMode()))
      ValuesX = "values-Xc.o";
    CmdArgs.push_back(Args.MakeArgString(TC.GetFilePath(ValuesX)));
    const char *ValuesXpg = "values-xpg6.o";
    if (LangStd && LangStd->getLanguage() == Language::C && !LangStd->isC99())
      ValuesXpg = "values-xpg4.o";
    CmdArgs.push_back(Args.MakeArgString(TC.GetFilePath(ValuesXpg)));

    CmdArgs.push_back(Args.MakeArgString(
        TC.getCompilerRT(Args, "crtbegin", ToolChain::FT_Object)));
  }

  Args.addAllArgs(CmdArgs, {options::OPT_L, options::OPT_u});
  TC.AddFilePathLibArgs(Args, CmdArgs);

  if (LTO != LTOK_None && !UseSDKLinker)
    addLTOOptions(TC, Args, CmdArgs, Output, Inputs, LTO == LTOK_Thin);

  Args.addAllArgs(CmdArgs, {options::OPT_T_Group, options::OPT_s,
                            options::OPT_t});

  AddLinkerInputs(TC, Inputs, Args, CmdArgs, JA);

  if (DefaultLibs) {
    if (D.CCCIsCXX() && TC.ShouldLinkCXXStdlib(Args)) {
      CmdArgs.push_back("-Bstatic");
      TC.AddCXXStdlibLibArgs(Args, CmdArgs);
    }
    // Silence warnings when linking C code with a C++ '-stdlib' argument.
    Args.ClaimAllArgs(options::OPT_stdlib_EQ);
    if (IsStatic)
      CmdArgs.push_back("-Bstatic");
    else
      CmdArgs.push_back("-Bdynamic");
    if (D.CCCIsCXX())
      CmdArgs.push_back("-lm");
    AddRunTimeLibs(TC, D, CmdArgs, Args);
    if (!Args.hasArg(options::OPT_nolibc))
      CmdArgs.push_back("-lc");
  }

  if (StartFiles) {
    CmdArgs.push_back(Args.MakeArgString(
        TC.getCompilerRT(Args, "crtend", ToolChain::FT_Object)));
    CmdArgs.push_back(Args.MakeArgString(TC.GetFilePath("crtn.o")));
  }

  C.addCommand(std::make_unique<Command>(
      JA, *this,
      UseSDKLinker ? ResponseFileSupport::None()
                   : ResponseFileSupport::AtFileCurCP(),
      Args.MakeArgString(Exec), CmdArgs, Inputs, Output));
}

Andromeda::Andromeda(const Driver &D, const llvm::Triple &Triple,
                     const ArgList &Args)
    : Generic_ELF(D, Triple, Args),
      LinkerPath(concat(D.SysRoot, "/usr/sdk/bin/ld")) {
  getFilePaths().push_back(
      concat(D.SysRoot, "/usr/sdk/lib/", getArchDir(Triple)));
}

llvm::StringRef Andromeda::getArchDir(const llvm::Triple &Triple) {
  if (Triple.getArch() == llvm::Triple::x86_64)
    return "amd64";
  return Triple.getArchName();
}

std::string Andromeda::getDynamicLinker(const ArgList &Args) const {
  return concat("/usr/lib/", getArchDir(getTriple()), "/ld.so.1");
}

Tool *Andromeda::buildLinker() const {
  return new tools::andromeda::Linker(*this);
}

void Andromeda::AddClangSystemIncludeArgs(const ArgList &DriverArgs,
                                          ArgStringList &CC1Args) const {
  const Driver &D = getDriver();

  if (DriverArgs.hasArg(options::OPT_nostdinc))
    return;

  if (!DriverArgs.hasArg(options::OPT_nobuiltininc))
    addSystemInclude(DriverArgs, CC1Args, concat(D.ResourceDir, "/include"));

  if (DriverArgs.hasArg(options::OPT_nostdlibinc))
    return;

  addSystemInclude(DriverArgs, CC1Args, concat(D.SysRoot, "/usr/sdk/include"));
}

void Andromeda::addLibCxxIncludePaths(const ArgList &DriverArgs,
                                      ArgStringList &CC1Args) const {
  addSystemInclude(DriverArgs, CC1Args,
                   concat(getDriver().SysRoot, "/usr/sdk/include/c++/v1"));
}

void Andromeda::AddCXXStdlibLibArgs(const ArgList &Args,
                                    ArgStringList &CmdArgs) const {
  switch (GetCXXStdlibType(Args)) {
  case ToolChain::CST_Libcxx:
    CmdArgs.push_back("-lc++");
    if (Args.hasArg(options::OPT_fexperimental_library))
      CmdArgs.push_back("-lc++experimental");
    CmdArgs.push_back("-lc++abi");
    CmdArgs.push_back("-lunwind");
    break;
  case ToolChain::CST_Libstdcxx:
    CmdArgs.push_back("-lstdc++");
    break;
  }
}
