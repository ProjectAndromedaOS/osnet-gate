#
# CDDL HEADER START
#
# The contents of this file are subject to the terms of the
# Common Development and Distribution License (the "License").
# You may not use this file except in compliance with the License.
#
# You can obtain a copy of the license at usr/src/OPENSOLARIS.LICENSE
# or http://www.opensolaris.org/os/licensing.
# See the License for the specific language governing permissions
# and limitations under the License.
#
# When distributing Covered Code, include this CDDL HEADER in each
# file and include the License file at usr/src/OPENSOLARIS.LICENSE.
# If applicable, add the following below this CDDL HEADER, with the
# fields enclosed by brackets "[]" replaced with your own identifying
# information: Portions Copyright [yyyy] [name of copyright owner]
#
# CDDL HEADER END
#

#
# Copyright (c) 2026 Luca De Pandis <git.69kft@slmail.me>
#

# TableGen generation rules of the retained LLVM 23.1.8 configuration
# (targets X86 AArch64 AMDGPU).  Derived from the CMake declarations by
# usr/src/contrib/llvm/andromeda/scripts/tblgen_rules.py; regenerate and
# review on every LLVM upgrade.  One rule per output: TBLGEN_RULES names
# the output relative to ${GENDIR} (CMake binary layout) and the TG_
# variables of that name describe it; see usr/src/tools/llvm/llvm.tablegen.mk.

TBLGEN_RULES+=	tools/clang/include/clang/AST/Attrs.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/Attrs.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/Attrs.inc=	1
TG_GEN.tools/clang/include/clang/AST/Attrs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/Attrs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/AST/Attrs.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/Attrs.inc=	-gen-clang-attr-classes
TG_TARGET.tools/clang/include/clang/AST/Attrs.inc=	ClangAttrClasses

TBLGEN_RULES+=	tools/clang/include/clang/AST/AttrImpl.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AttrImpl.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AttrImpl.inc=	5
TG_GEN.tools/clang/include/clang/AST/AttrImpl.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AttrImpl.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/AST/AttrImpl.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AttrImpl.inc=	-gen-clang-attr-impl
TG_TARGET.tools/clang/include/clang/AST/AttrImpl.inc=	ClangAttrImpl

TBLGEN_RULES+=	tools/clang/include/clang/AST/AttrTextNodeDump.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	9
TG_GEN.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	-gen-clang-attr-text-node-dump
TG_TARGET.tools/clang/include/clang/AST/AttrTextNodeDump.inc=	ClangAttrTextDump

TBLGEN_RULES+=	tools/clang/include/clang/AST/AttrNodeTraverse.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	13
TG_GEN.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	-gen-clang-attr-node-traverse
TG_TARGET.tools/clang/include/clang/AST/AttrNodeTraverse.inc=	ClangAttrTraverse

TBLGEN_RULES+=	tools/clang/include/clang/AST/AttrVisitor.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AttrVisitor.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AttrVisitor.inc=	17
TG_GEN.tools/clang/include/clang/AST/AttrVisitor.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AttrVisitor.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/AST/AttrVisitor.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AttrVisitor.inc=	-gen-clang-attr-ast-visitor
TG_TARGET.tools/clang/include/clang/AST/AttrVisitor.inc=	ClangAttrVisitor

TBLGEN_RULES+=	tools/clang/include/clang/AST/StmtNodes.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/StmtNodes.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/StmtNodes.inc=	21
TG_GEN.tools/clang/include/clang/AST/StmtNodes.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/StmtNodes.inc=	${LLVM_SRC}/clang/include/clang/Basic/StmtNodes.td
TG_INCLUDES.tools/clang/include/clang/AST/StmtNodes.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/StmtNodes.inc=	-gen-clang-stmt-nodes
TG_TARGET.tools/clang/include/clang/AST/StmtNodes.inc=	ClangStmtNodes

TBLGEN_RULES+=	tools/clang/include/clang/AST/DeclNodes.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/DeclNodes.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/DeclNodes.inc=	25
TG_GEN.tools/clang/include/clang/AST/DeclNodes.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/DeclNodes.inc=	${LLVM_SRC}/clang/include/clang/Basic/DeclNodes.td
TG_INCLUDES.tools/clang/include/clang/AST/DeclNodes.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/DeclNodes.inc=	-gen-clang-decl-nodes
TG_TARGET.tools/clang/include/clang/AST/DeclNodes.inc=	ClangDeclNodes

TBLGEN_RULES+=	tools/clang/include/clang/AST/TypeNodes.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/TypeNodes.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/TypeNodes.inc=	29
TG_GEN.tools/clang/include/clang/AST/TypeNodes.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/TypeNodes.inc=	${LLVM_SRC}/clang/include/clang/Basic/TypeNodes.td
TG_INCLUDES.tools/clang/include/clang/AST/TypeNodes.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/TypeNodes.inc=	-gen-clang-type-nodes
TG_TARGET.tools/clang/include/clang/AST/TypeNodes.inc=	ClangTypeNodes

TBLGEN_RULES+=	tools/clang/include/clang/AST/AbstractBasicReader.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AbstractBasicReader.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AbstractBasicReader.inc=	33
TG_GEN.tools/clang/include/clang/AST/AbstractBasicReader.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AbstractBasicReader.inc=	${LLVM_SRC}/clang/include/clang/AST/PropertiesBase.td
TG_INCLUDES.tools/clang/include/clang/AST/AbstractBasicReader.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AbstractBasicReader.inc=	-gen-clang-basic-reader
TG_TARGET.tools/clang/include/clang/AST/AbstractBasicReader.inc=	ClangAbstractBasicReader

TBLGEN_RULES+=	tools/clang/include/clang/AST/AbstractBasicWriter.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	37
TG_GEN.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	${LLVM_SRC}/clang/include/clang/AST/PropertiesBase.td
TG_INCLUDES.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	-gen-clang-basic-writer
TG_TARGET.tools/clang/include/clang/AST/AbstractBasicWriter.inc=	ClangAbstractBasicWriter

TBLGEN_RULES+=	tools/clang/include/clang/AST/AbstractTypeReader.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AbstractTypeReader.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AbstractTypeReader.inc=	41
TG_GEN.tools/clang/include/clang/AST/AbstractTypeReader.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AbstractTypeReader.inc=	${LLVM_SRC}/clang/include/clang/AST/TypeProperties.td
TG_INCLUDES.tools/clang/include/clang/AST/AbstractTypeReader.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AbstractTypeReader.inc=	-gen-clang-type-reader
TG_TARGET.tools/clang/include/clang/AST/AbstractTypeReader.inc=	ClangAbstractTypeReader

TBLGEN_RULES+=	tools/clang/include/clang/AST/AbstractTypeWriter.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	45
TG_GEN.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	${LLVM_SRC}/clang/include/clang/AST/TypeProperties.td
TG_INCLUDES.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	-gen-clang-type-writer
TG_TARGET.tools/clang/include/clang/AST/AbstractTypeWriter.inc=	ClangAbstractTypeWriter

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentNodes.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentNodes.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentNodes.inc=	49
TG_GEN.tools/clang/include/clang/AST/CommentNodes.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentNodes.inc=	${LLVM_SRC}/clang/include/clang/Basic/CommentNodes.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentNodes.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentNodes.inc=	-gen-clang-comment-nodes
TG_TARGET.tools/clang/include/clang/AST/CommentNodes.inc=	ClangCommentNodes

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentHTMLTags.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentHTMLTags.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentHTMLTags.inc=	53
TG_GEN.tools/clang/include/clang/AST/CommentHTMLTags.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentHTMLTags.inc=	${LLVM_SRC}/clang/include/clang/AST/CommentHTMLTags.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentHTMLTags.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentHTMLTags.inc=	-gen-clang-comment-html-tags
TG_TARGET.tools/clang/include/clang/AST/CommentHTMLTags.inc=	ClangCommentHTMLTags

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	57
TG_GEN.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	${LLVM_SRC}/clang/include/clang/AST/CommentHTMLTags.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	-gen-clang-comment-html-tags-properties
TG_TARGET.tools/clang/include/clang/AST/CommentHTMLTagsProperties.inc=	ClangCommentHTMLTagsProperties

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	61
TG_GEN.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	${LLVM_SRC}/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	-gen-clang-comment-html-named-character-references
TG_TARGET.tools/clang/include/clang/AST/CommentHTMLNamedCharacterReferences.inc=	ClangCommentHTMLNamedCharacterReferences

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentCommandInfo.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentCommandInfo.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentCommandInfo.inc=	65
TG_GEN.tools/clang/include/clang/AST/CommentCommandInfo.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentCommandInfo.inc=	${LLVM_SRC}/clang/include/clang/AST/CommentCommands.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentCommandInfo.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentCommandInfo.inc=	-gen-clang-comment-command-info
TG_TARGET.tools/clang/include/clang/AST/CommentCommandInfo.inc=	ClangCommentCommandInfo

TBLGEN_RULES+=	tools/clang/include/clang/AST/CommentCommandList.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/CommentCommandList.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/CommentCommandList.inc=	69
TG_GEN.tools/clang/include/clang/AST/CommentCommandList.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/CommentCommandList.inc=	${LLVM_SRC}/clang/include/clang/AST/CommentCommands.td
TG_INCLUDES.tools/clang/include/clang/AST/CommentCommandList.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/CommentCommandList.inc=	-gen-clang-comment-command-list
TG_TARGET.tools/clang/include/clang/AST/CommentCommandList.inc=	ClangCommentCommandList

TBLGEN_RULES+=	tools/clang/include/clang/AST/StmtDataCollectors.inc
TG_CMAKELISTS.tools/clang/include/clang/AST/StmtDataCollectors.inc=	clang/include/clang/AST/CMakeLists.txt
TG_LINE.tools/clang/include/clang/AST/StmtDataCollectors.inc=	73
TG_GEN.tools/clang/include/clang/AST/StmtDataCollectors.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/AST/StmtDataCollectors.inc=	${LLVM_SRC}/clang/include/clang/AST/StmtDataCollectors.td
TG_INCLUDES.tools/clang/include/clang/AST/StmtDataCollectors.inc=	${LLVM_SRC}/clang/include/clang/AST
TG_ARGS.tools/clang/include/clang/AST/StmtDataCollectors.inc=	-gen-clang-data-collectors
TG_TARGET.tools/clang/include/clang/AST/StmtDataCollectors.inc=	StmtDataCollectors

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticASTKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	-gen-clang-diags-defs -clang-component=AST
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticASTKinds.inc=	ClangDiagnosticAST

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	-gen-clang-diags-defs -clang-component=Analysis
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticAnalysisKinds.inc=	ClangDiagnosticAnalysis

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	-gen-clang-diags-defs -clang-component=Comment
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommentKinds.inc=	ClangDiagnosticComment

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	-gen-clang-diags-defs -clang-component=Common
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommonKinds.inc=	ClangDiagnosticCommon

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	-gen-clang-diags-defs -clang-component=CrossTU
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCrossTUKinds.inc=	ClangDiagnosticCrossTU

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	-gen-clang-diags-defs -clang-component=Driver
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticDriverKinds.inc=	ClangDiagnosticDriver

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	-gen-clang-diags-defs -clang-component=Frontend
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticFrontendKinds.inc=	ClangDiagnosticFrontend

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	-gen-clang-diags-defs -clang-component=InstallAPI
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticInstallAPIKinds.inc=	ClangDiagnosticInstallAPI

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticLexKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	-gen-clang-diags-defs -clang-component=Lex
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticLexKinds.inc=	ClangDiagnosticLex

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticParseKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	-gen-clang-diags-defs -clang-component=Parse
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticParseKinds.inc=	ClangDiagnosticParse

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	-gen-clang-diags-defs -clang-component=Refactoring
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticRefactoringKinds.inc=	ClangDiagnosticRefactoring

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	-gen-clang-diags-defs -clang-component=Sema
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSemaKinds.inc=	ClangDiagnosticSema

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	-gen-clang-diags-defs -clang-component=Serialization
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSerializationKinds.inc=	ClangDiagnosticSerialization

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	2
TG_GEN.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	-gen-clang-diags-defs -clang-component=Trap
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticTrapKinds.inc=	ClangDiagnosticTrap

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticASTEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	-gen-clang-diags-enums -clang-component=AST
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticASTEnums.inc=	ClangDiagnosticASTEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	-gen-clang-diags-enums -clang-component=Analysis
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticAnalysisEnums.inc=	ClangDiagnosticAnalysisEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	-gen-clang-diags-enums -clang-component=Comment
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommentEnums.inc=	ClangDiagnosticCommentEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	-gen-clang-diags-enums -clang-component=Common
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommonEnums.inc=	ClangDiagnosticCommonEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	-gen-clang-diags-enums -clang-component=CrossTU
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCrossTUEnums.inc=	ClangDiagnosticCrossTUEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	-gen-clang-diags-enums -clang-component=Driver
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticDriverEnums.inc=	ClangDiagnosticDriverEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	-gen-clang-diags-enums -clang-component=Frontend
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticFrontendEnums.inc=	ClangDiagnosticFrontendEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	-gen-clang-diags-enums -clang-component=InstallAPI
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticInstallAPIEnums.inc=	ClangDiagnosticInstallAPIEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticLexEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	-gen-clang-diags-enums -clang-component=Lex
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticLexEnums.inc=	ClangDiagnosticLexEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticParseEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	-gen-clang-diags-enums -clang-component=Parse
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticParseEnums.inc=	ClangDiagnosticParseEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	-gen-clang-diags-enums -clang-component=Refactoring
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticRefactoringEnums.inc=	ClangDiagnosticRefactoringEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	-gen-clang-diags-enums -clang-component=Sema
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSemaEnums.inc=	ClangDiagnosticSemaEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	-gen-clang-diags-enums -clang-component=Serialization
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSerializationEnums.inc=	ClangDiagnosticSerializationEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	7
TG_GEN.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	-gen-clang-diags-enums -clang-component=Trap
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticTrapEnums.inc=	ClangDiagnosticTrapEnums

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=AST
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticASTCompatIDs.inc=	ClangDiagnosticASTCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Analysis
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticAnalysisCompatIDs.inc=	ClangDiagnosticAnalysisCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Comment
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommentCompatIDs.inc=	ClangDiagnosticCommentCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Common
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommonCompatIDs.inc=	ClangDiagnosticCommonCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=CrossTU
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCrossTUCompatIDs.inc=	ClangDiagnosticCrossTUCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Driver
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticDriverCompatIDs.inc=	ClangDiagnosticDriverCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Frontend
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticFrontendCompatIDs.inc=	ClangDiagnosticFrontendCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=InstallAPI
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticInstallAPICompatIDs.inc=	ClangDiagnosticInstallAPICompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Lex
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticLexCompatIDs.inc=	ClangDiagnosticLexCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Parse
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticParseCompatIDs.inc=	ClangDiagnosticParseCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Refactoring
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticRefactoringCompatIDs.inc=	ClangDiagnosticRefactoringCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Sema
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSemaCompatIDs.inc=	ClangDiagnosticSemaCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Serialization
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSerializationCompatIDs.inc=	ClangDiagnosticSerializationCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	12
TG_GEN.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	-gen-clang-diags-compat-ids -clang-component=Trap
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticTrapCompatIDs.inc=	ClangDiagnosticTrapCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticASTInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	-gen-clang-diags-iface -clang-component=AST
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticASTInterface.inc=	ClangDiagnosticASTInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	-gen-clang-diags-iface -clang-component=Analysis
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticAnalysisInterface.inc=	ClangDiagnosticAnalysisInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	-gen-clang-diags-iface -clang-component=Comment
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommentInterface.inc=	ClangDiagnosticCommentInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	-gen-clang-diags-iface -clang-component=Common
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCommonInterface.inc=	ClangDiagnosticCommonInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	-gen-clang-diags-iface -clang-component=CrossTU
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticCrossTUInterface.inc=	ClangDiagnosticCrossTUInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	-gen-clang-diags-iface -clang-component=Driver
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticDriverInterface.inc=	ClangDiagnosticDriverInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	-gen-clang-diags-iface -clang-component=Frontend
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticFrontendInterface.inc=	ClangDiagnosticFrontendInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	-gen-clang-diags-iface -clang-component=InstallAPI
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticInstallAPIInterface.inc=	ClangDiagnosticInstallAPIInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticLexInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	-gen-clang-diags-iface -clang-component=Lex
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticLexInterface.inc=	ClangDiagnosticLexInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticParseInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	-gen-clang-diags-iface -clang-component=Parse
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticParseInterface.inc=	ClangDiagnosticParseInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	-gen-clang-diags-iface -clang-component=Refactoring
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticRefactoringInterface.inc=	ClangDiagnosticRefactoringInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	-gen-clang-diags-iface -clang-component=Sema
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSemaInterface.inc=	ClangDiagnosticSemaInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	-gen-clang-diags-iface -clang-component=Serialization
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticSerializationInterface.inc=	ClangDiagnosticSerializationInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	17
TG_GEN.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	-gen-clang-diags-iface -clang-component=Trap
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticTrapInterface.inc=	ClangDiagnosticTrapInterface

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticGroups.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	37
TG_GEN.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	-gen-clang-diag-groups
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticGroups.inc=	ClangDiagnosticGroups

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticIndexName.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	41
TG_GEN.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	-gen-clang-diags-index-name
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticIndexName.inc=	ClangDiagnosticIndexName

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticStableIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	45
TG_GEN.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	-gen-clang-diags-stable-ids
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticStableIDs.inc=	ClangDiagnosticStableIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	49
TG_GEN.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic/Diagnostic.td
TG_INCLUDES.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	-gen-clang-diags-compat-ids
TG_TARGET.tools/clang/include/clang/Basic/DiagnosticAllCompatIDs.inc=	ClangDiagnosticAllCompatIDs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/AttrList.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/AttrList.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/AttrList.inc=	54
TG_GEN.tools/clang/include/clang/Basic/AttrList.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/AttrList.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/AttrList.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/AttrList.inc=	-gen-clang-attr-list
TG_TARGET.tools/clang/include/clang/Basic/AttrList.inc=	ClangAttrList

TBLGEN_RULES+=	tools/clang/include/clang/Basic/AttrParsedAttrList.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	59
TG_GEN.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/AttrParsedAttrList.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	-gen-clang-attr-parsed-attr-list
TG_TARGET.tools/clang/include/clang/Basic/AttrParsedAttrList.inc=	ClangAttrParsedAttrList

TBLGEN_RULES+=	tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	64
TG_GEN.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	-gen-clang-attr-subject-match-rule-list
TG_TARGET.tools/clang/include/clang/Basic/AttrSubMatchRulesList.inc=	ClangAttrSubjectMatchRuleList

TBLGEN_RULES+=	tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	69
TG_GEN.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	-gen-clang-regular-keyword-attr-info
TG_TARGET.tools/clang/include/clang/Basic/RegularKeywordAttrInfo.inc=	ClangRegularKeywordAttrInfo

TBLGEN_RULES+=	tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	75
TG_GEN.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	-gen-clang-attr-has-attribute-impl
TG_TARGET.tools/clang/include/clang/Basic/AttrHasAttributeImpl.inc=	ClangAttrHasAttributeImpl

TBLGEN_RULES+=	tools/clang/include/clang/Basic/CXX11AttributeInfo.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	81
TG_GEN.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	-gen-cxx11-attribute-info
TG_TARGET.tools/clang/include/clang/Basic/CXX11AttributeInfo.inc=	CXX11AttributeInfo

TBLGEN_RULES+=	tools/clang/include/clang/Basic/AttributeSpellingList.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	87
TG_GEN.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Basic/AttributeSpellingList.inc= \
	${LLVM_SRC}/clang/include/clang/Basic \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	-gen-attribute-spelling-list
TG_TARGET.tools/clang/include/clang/Basic/AttributeSpellingList.inc=	AttributeSpellingList

TBLGEN_RULES+=	tools/clang/include/clang/Basic/Builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/Builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/Builtins.inc=	93
TG_GEN.tools/clang/include/clang/Basic/Builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/Builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/Builtins.td
TG_INCLUDES.tools/clang/include/clang/Basic/Builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/Builtins.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/Builtins.inc=	ClangBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsAArch64.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	97
TG_GEN.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsAArch64.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsAArch64.inc=	ClangBuiltinsAArch64

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	101
TG_GEN.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsAMDGPU.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsAMDGPU.inc=	ClangBuiltinsAMDGPU

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsBPF.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	105
TG_GEN.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsBPF.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsBPF.inc=	ClangBuiltinsBPF

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsDirectX.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	109
TG_GEN.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsDirectX.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsDirectX.inc=	ClangBuiltinsDirectX

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsHexagon.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	113
TG_GEN.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsHexagon.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsHexagon.inc=	ClangBuiltinsHexagon

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsNVPTX.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	117
TG_GEN.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsNVPTX.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsNVPTX.inc=	ClangBuiltinsNVPTX

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsRISCV.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	121
TG_GEN.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsRISCV.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsRISCV.inc=	ClangBuiltinsRISCV

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	125
TG_GEN.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsSPIRVCommon.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsSPIRVCommon.inc=	ClangBuiltinsSPIRVCommon

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	129
TG_GEN.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsSPIRVVK.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsSPIRVVK.inc=	ClangBuiltinsSPIRVVK

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	133
TG_GEN.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsSPIRVCL.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsSPIRVCL.inc=	ClangBuiltinsSPIRVCL

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsSystemZ.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	137
TG_GEN.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsSystemZ.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsSystemZ.inc=	ClangBuiltinsSystemZ

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsX86.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsX86.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsX86.inc=	141
TG_GEN.tools/clang/include/clang/Basic/BuiltinsX86.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsX86.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsX86.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsX86.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsX86.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsX86.inc=	ClangBuiltinsX86

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsX86_64.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	145
TG_GEN.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsX86_64.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsX86_64.inc=	ClangBuiltinsX86_64

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinsZOS.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	149
TG_GEN.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinsZOS.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	-gen-clang-builtins
TG_TARGET.tools/clang/include/clang/Basic/BuiltinsZOS.inc=	ClangBuiltinsZOS

TBLGEN_RULES+=	tools/clang/include/clang/Basic/BuiltinTemplates.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	153
TG_GEN.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	${LLVM_SRC}/clang/include/clang/Basic/BuiltinTemplates.td
TG_INCLUDES.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	-gen-clang-builtin-templates
TG_TARGET.tools/clang/include/clang/Basic/BuiltinTemplates.inc=	ClangBuiltinTemplates

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_neon.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_neon.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_neon.inc=	158
TG_GEN.tools/clang/include/clang/Basic/arm_neon.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_neon.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_neon.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_neon.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_neon.inc=	-gen-arm-neon-sema
TG_TARGET.tools/clang/include/clang/Basic/arm_neon.inc=	ClangARMNeon

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_fp16.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_fp16.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_fp16.inc=	161
TG_GEN.tools/clang/include/clang/Basic/arm_fp16.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_fp16.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_fp16.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_fp16.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_fp16.inc=	-gen-arm-neon-sema
TG_TARGET.tools/clang/include/clang/Basic/arm_fp16.inc=	ClangARMFP16

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_immcheck_types.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	164
TG_GEN.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	-gen-arm-immcheck-types
TG_TARGET.tools/clang/include/clang/Basic/arm_immcheck_types.inc=	ClangARMImmChecks

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_mve_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	167
TG_GEN.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_mve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	-gen-arm-mve-builtin-def
TG_TARGET.tools/clang/include/clang/Basic/arm_mve_builtins.inc=	ClangARMMveBuiltinsDef

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	170
TG_GEN.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_mve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	-gen-arm-mve-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/arm_mve_builtin_cg.inc=	ClangARMMveBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	173
TG_GEN.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_mve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	-gen-arm-mve-builtin-sema
TG_TARGET.tools/clang/include/clang/Basic/arm_mve_builtin_sema.inc=	ClangARMMveBuiltinSema

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	176
TG_GEN.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_mve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	-gen-arm-mve-builtin-aliases
TG_TARGET.tools/clang/include/clang/Basic/arm_mve_builtin_aliases.inc=	ClangARMMveBuiltinAliases

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	179
TG_GEN.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	-gen-arm-sve-builtins
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_builtins.inc=	ClangARMSveBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_builtins.json
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_builtins.json=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_builtins.json=	182
TG_GEN.tools/clang/include/clang/Basic/arm_sve_builtins.json=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_builtins.json=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_builtins.json=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_builtins.json=	-gen-arm-sve-builtins-json
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_builtins.json=	ClangARMSveBuiltinsJSON

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	185
TG_GEN.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	-gen-arm-sve-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_builtin_cg.inc=	ClangARMSveBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_typeflags.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	188
TG_GEN.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	-gen-arm-sve-typeflags
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_typeflags.inc=	ClangARMSveTypeFlags

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	191
TG_GEN.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	-gen-arm-sve-sema-rangechecks
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_sema_rangechecks.inc=	ClangARMSveSemaRangeChecks

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	194
TG_GEN.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	-gen-arm-sve-streaming-attrs
TG_TARGET.tools/clang/include/clang/Basic/arm_sve_streaming_attrs.inc=	ClangARMSveStreamingAttrs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	197
TG_GEN.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	-gen-arm-sme-builtins
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_builtins.inc=	ClangARMSmeBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_builtins.json
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_builtins.json=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_builtins.json=	200
TG_GEN.tools/clang/include/clang/Basic/arm_sme_builtins.json=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_builtins.json=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_builtins.json=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_builtins.json=	-gen-arm-sme-builtins-json
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_builtins.json=	ClangARMSmeBuiltinsJSON

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	203
TG_GEN.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	-gen-arm-sme-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_builtin_cg.inc=	ClangARMSmeBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	206
TG_GEN.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	-gen-arm-sme-sema-rangechecks
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_sema_rangechecks.inc=	ClangARMSmeSemaRangeChecks

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	209
TG_GEN.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	-gen-arm-sme-streaming-attrs
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_streaming_attrs.inc=	ClangARMSmeStreamingAttrs

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	212
TG_GEN.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	-gen-arm-sme-builtin-za-state
TG_TARGET.tools/clang/include/clang/Basic/arm_sme_builtins_za_state.inc=	ClangARMSmeBuiltinsZAState

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_cde_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	215
TG_GEN.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_cde.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	-gen-arm-cde-builtin-def
TG_TARGET.tools/clang/include/clang/Basic/arm_cde_builtins.inc=	ClangARMCdeBuiltinsDef

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	218
TG_GEN.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_cde.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	-gen-arm-cde-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/arm_cde_builtin_cg.inc=	ClangARMCdeBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	221
TG_GEN.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_cde.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	-gen-arm-cde-builtin-sema
TG_TARGET.tools/clang/include/clang/Basic/arm_cde_builtin_sema.inc=	ClangARMCdeBuiltinSema

TBLGEN_RULES+=	tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	224
TG_GEN.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	${LLVM_SRC}/clang/include/clang/Basic/arm_cde.td
TG_INCLUDES.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	-gen-arm-cde-builtin-aliases
TG_TARGET.tools/clang/include/clang/Basic/arm_cde_builtin_aliases.inc=	ClangARMCdeBuiltinAliases

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_vector_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	227
TG_GEN.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	-gen-riscv-vector-builtins
TG_TARGET.tools/clang/include/clang/Basic/riscv_vector_builtins.inc=	ClangRISCVVectorBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	230
TG_GEN.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	-gen-riscv-vector-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/riscv_vector_builtin_cg.inc=	ClangRISCVVectorBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	233
TG_GEN.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	-gen-riscv-vector-builtin-sema
TG_TARGET.tools/clang/include/clang/Basic/riscv_vector_builtin_sema.inc=	ClangRISCVVectorBuiltinSema

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	236
TG_GEN.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_sifive_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	-gen-riscv-sifive-vector-builtins
TG_TARGET.tools/clang/include/clang/Basic/riscv_sifive_vector_builtins.inc=	ClangRISCVSiFiveVectorBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	239
TG_GEN.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_sifive_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	-gen-riscv-sifive-vector-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_cg.inc=	ClangRISCVSiFiveVectorBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	242
TG_GEN.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_sifive_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	-gen-riscv-sifive-vector-builtin-sema
TG_TARGET.tools/clang/include/clang/Basic/riscv_sifive_vector_builtin_sema.inc=	ClangRISCVSiFiveVectorBuiltinSema

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	245
TG_GEN.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_andes_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	-gen-riscv-andes-vector-builtins
TG_TARGET.tools/clang/include/clang/Basic/riscv_andes_vector_builtins.inc=	ClangRISCVAndesVectorBuiltins

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	248
TG_GEN.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_andes_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	-gen-riscv-andes-vector-builtin-codegen
TG_TARGET.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_cg.inc=	ClangRISCVAndesVectorBuiltinCG

TBLGEN_RULES+=	tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc
TG_CMAKELISTS.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	clang/include/clang/Basic/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	251
TG_GEN.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic/riscv_andes_vector.td
TG_INCLUDES.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	-gen-riscv-andes-vector-builtin-sema
TG_TARGET.tools/clang/include/clang/Basic/riscv_andes_vector_builtin_sema.inc=	ClangRISCVAndesVectorBuiltinSema

TBLGEN_RULES+=	tools/clang/include/clang/Options/Options.inc
TG_CMAKELISTS.tools/clang/include/clang/Options/Options.inc=	clang/include/clang/Options/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Options/Options.inc=	2
TG_GEN.tools/clang/include/clang/Options/Options.inc=	llvm-tblgen
TG_TD.tools/clang/include/clang/Options/Options.inc=	${LLVM_SRC}/clang/include/clang/Options/Options.td
TG_INCLUDES.tools/clang/include/clang/Options/Options.inc=	${LLVM_SRC}/clang/include/clang/Options
TG_ARGS.tools/clang/include/clang/Options/Options.inc=	-gen-opt-parser-defs
TG_TARGET.tools/clang/include/clang/Options/Options.inc=	ClangDriverOptions

TBLGEN_RULES+=	tools/clang/include/clang/Parse/AttrParserStringSwitches.inc
TG_CMAKELISTS.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	clang/include/clang/Parse/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	1
TG_GEN.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc= \
	${LLVM_SRC}/clang/include/clang/Parse \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	-gen-clang-attr-parser-string-switches
TG_TARGET.tools/clang/include/clang/Parse/AttrParserStringSwitches.inc=	ClangAttrParserStringSwitches

TBLGEN_RULES+=	tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc
TG_CMAKELISTS.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	clang/include/clang/Parse/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	6
TG_GEN.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc= \
	${LLVM_SRC}/clang/include/clang/Parse \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	-gen-clang-attr-subject-match-rules-parser-string-switches
TG_TARGET.tools/clang/include/clang/Parse/AttrSubMatchRulesParserStringSwitches.inc=	ClangAttrSubMatchRulesParserStringSwitches

TBLGEN_RULES+=	tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc
TG_CMAKELISTS.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	clang/include/clang/Sema/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	1
TG_GEN.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc= \
	${LLVM_SRC}/clang/include/clang/Sema \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	-gen-clang-attr-template-instantiate
TG_TARGET.tools/clang/include/clang/Sema/AttrTemplateInstantiate.inc=	ClangAttrTemplateInstantiate

TBLGEN_RULES+=	tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc
TG_CMAKELISTS.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	clang/include/clang/Sema/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	6
TG_GEN.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc= \
	${LLVM_SRC}/clang/include/clang/Sema \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	-gen-clang-attr-parsed-attr-kinds
TG_TARGET.tools/clang/include/clang/Sema/AttrParsedAttrKinds.inc=	ClangAttrParsedAttrKinds

TBLGEN_RULES+=	tools/clang/include/clang/Sema/AttrIsTypeDependent.inc
TG_CMAKELISTS.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	clang/include/clang/Sema/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	11
TG_GEN.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc= \
	${LLVM_SRC}/clang/include/clang/Sema \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	-gen-clang-attr-is-type-dependent
TG_TARGET.tools/clang/include/clang/Sema/AttrIsTypeDependent.inc=	ClangAttrIsTypeDependent

TBLGEN_RULES+=	tools/clang/include/clang/Sema/AttrSpellingListIndex.inc
TG_CMAKELISTS.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	clang/include/clang/Sema/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	16
TG_GEN.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc= \
	${LLVM_SRC}/clang/include/clang/Sema \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	-gen-clang-attr-spelling-index
TG_TARGET.tools/clang/include/clang/Sema/AttrSpellingListIndex.inc=	ClangAttrSpellingListIndex

TBLGEN_RULES+=	tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc
TG_CMAKELISTS.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	clang/include/clang/Sema/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	21
TG_GEN.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc= \
	${LLVM_SRC}/clang/include/clang/Sema \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	-gen-clang-attr-parsed-attr-impl
TG_TARGET.tools/clang/include/clang/Sema/AttrParsedAttrImpl.inc=	ClangAttrParsedAttrImpl

TBLGEN_RULES+=	tools/clang/include/clang/Serialization/AttrPCHRead.inc
TG_CMAKELISTS.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	clang/include/clang/Serialization/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	1
TG_GEN.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Serialization/AttrPCHRead.inc= \
	${LLVM_SRC}/clang/include/clang/Serialization \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	-gen-clang-attr-pch-read
TG_TARGET.tools/clang/include/clang/Serialization/AttrPCHRead.inc=	ClangAttrPCHRead

TBLGEN_RULES+=	tools/clang/include/clang/Serialization/AttrPCHWrite.inc
TG_CMAKELISTS.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	clang/include/clang/Serialization/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	6
TG_GEN.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/include/clang/Serialization/AttrPCHWrite.inc= \
	${LLVM_SRC}/clang/include/clang/Serialization \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	-gen-clang-attr-pch-write
TG_TARGET.tools/clang/include/clang/Serialization/AttrPCHWrite.inc=	ClangAttrPCHWrite

TBLGEN_RULES+=	tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc
TG_CMAKELISTS.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	clang/include/clang/StaticAnalyzer/Checkers/CMakeLists.txt
TG_LINE.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	1
TG_GEN.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	${LLVM_SRC}/clang/include/clang/StaticAnalyzer/Checkers/Checkers.td
TG_INCLUDES.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	${LLVM_SRC}/clang/include/clang/StaticAnalyzer/Checkers
TG_ARGS.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	-gen-clang-sa-checkers
TG_TARGET.tools/clang/include/clang/StaticAnalyzer/Checkers/Checkers.inc=	ClangSACheckers

TBLGEN_RULES+=	tools/clang/include/clang/Tooling/Syntax/Nodes.inc
TG_CMAKELISTS.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	clang/include/clang/Tooling/Syntax/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	1
TG_GEN.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	${LLVM_SRC}/clang/include/clang/Tooling/Syntax/Nodes.td
TG_INCLUDES.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	${LLVM_SRC}/clang/include/clang/Tooling/Syntax
TG_ARGS.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	-gen-clang-syntax-node-list
TG_TARGET.tools/clang/include/clang/Tooling/Syntax/Nodes.inc=	ClangSyntaxNodeList

TBLGEN_RULES+=	tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc
TG_CMAKELISTS.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	clang/include/clang/Tooling/Syntax/CMakeLists.txt
TG_LINE.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	5
TG_GEN.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	clang-tblgen
TG_TD.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	${LLVM_SRC}/clang/include/clang/Tooling/Syntax/Nodes.td
TG_INCLUDES.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	${LLVM_SRC}/clang/include/clang/Tooling/Syntax
TG_ARGS.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	-gen-clang-syntax-node-classes
TG_TARGET.tools/clang/include/clang/Tooling/Syntax/NodeClasses.inc=	ClangSyntaxNodeClasses

TBLGEN_RULES+=	tools/clang/lib/AST/Opcodes.inc
TG_CMAKELISTS.tools/clang/lib/AST/Opcodes.inc=	clang/lib/AST/CMakeLists.txt
TG_LINE.tools/clang/lib/AST/Opcodes.inc=	13
TG_GEN.tools/clang/lib/AST/Opcodes.inc=	clang-tblgen
TG_TD.tools/clang/lib/AST/Opcodes.inc=	${LLVM_SRC}/clang/lib/AST/ByteCode/Opcodes.td
TG_INCLUDES.tools/clang/lib/AST/Opcodes.inc=	${LLVM_SRC}/clang/lib/AST
TG_ARGS.tools/clang/lib/AST/Opcodes.inc=	-gen-clang-opcodes
TG_TARGET.tools/clang/lib/AST/Opcodes.inc=	Opcodes

TBLGEN_RULES+=	tools/clang/lib/AST/AttrDocTable.inc
TG_CMAKELISTS.tools/clang/lib/AST/AttrDocTable.inc=	clang/lib/AST/CMakeLists.txt
TG_LINE.tools/clang/lib/AST/AttrDocTable.inc=	18
TG_GEN.tools/clang/lib/AST/AttrDocTable.inc=	clang-tblgen
TG_TD.tools/clang/lib/AST/AttrDocTable.inc=	${LLVM_SRC}/clang/include/clang/Basic/Attr.td
TG_INCLUDES.tools/clang/lib/AST/AttrDocTable.inc= \
	${LLVM_SRC}/clang/lib/AST \
	${LLVM_SRC}/clang/include
TG_ARGS.tools/clang/lib/AST/AttrDocTable.inc=	-gen-clang-attr-doc-table
TG_TARGET.tools/clang/lib/AST/AttrDocTable.inc=	ClangAttrDocTable

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_bf16.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_bf16.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_bf16.h=	459
TG_GEN.tools/clang/lib/Headers/arm_bf16.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_bf16.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_bf16.td
TG_INCLUDES.tools/clang/lib/Headers/arm_bf16.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_bf16.h=	-gen-arm-bf16

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_cde.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_cde.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_cde.h=	459
TG_GEN.tools/clang/lib/Headers/arm_cde.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_cde.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_cde.td
TG_INCLUDES.tools/clang/lib/Headers/arm_cde.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_cde.h=	-gen-arm-cde-header

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_fp16.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_fp16.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_fp16.h=	459
TG_GEN.tools/clang/lib/Headers/arm_fp16.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_fp16.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_fp16.td
TG_INCLUDES.tools/clang/lib/Headers/arm_fp16.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_fp16.h=	-gen-arm-fp16

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_mve.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_mve.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_mve.h=	459
TG_GEN.tools/clang/lib/Headers/arm_mve.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_mve.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_mve.td
TG_INCLUDES.tools/clang/lib/Headers/arm_mve.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_mve.h=	-gen-arm-mve-header

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_neon.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_neon.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_neon.h=	459
TG_GEN.tools/clang/lib/Headers/arm_neon.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_neon.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_neon.td
TG_INCLUDES.tools/clang/lib/Headers/arm_neon.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_neon.h=	-gen-arm-neon

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_sme.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_sme.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_sme.h=	459
TG_GEN.tools/clang/lib/Headers/arm_sme.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_sme.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_sme.td
TG_INCLUDES.tools/clang/lib/Headers/arm_sme.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_sme.h=	-gen-arm-sme-header

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_sve.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_sve.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_sve.h=	459
TG_GEN.tools/clang/lib/Headers/arm_sve.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_sve.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_sve.td
TG_INCLUDES.tools/clang/lib/Headers/arm_sve.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_sve.h=	-gen-arm-sve-header

TBLGEN_RULES+=	tools/clang/lib/Headers/arm_vector_types.h
TG_CMAKELISTS.tools/clang/lib/Headers/arm_vector_types.h=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/arm_vector_types.h=	459
TG_GEN.tools/clang/lib/Headers/arm_vector_types.h=	clang-tblgen
TG_TD.tools/clang/lib/Headers/arm_vector_types.h=	${LLVM_SRC}/clang/include/clang/Basic/arm_neon.td
TG_INCLUDES.tools/clang/lib/Headers/arm_vector_types.h= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/arm_vector_types.h=	-gen-arm-vector-type

TBLGEN_RULES+=	tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc
TG_CMAKELISTS.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc=	459
TG_GEN.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc=	clang-tblgen
TG_TD.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc=	${LLVM_SRC}/clang/include/clang/Basic/HLSLIntrinsics.td
TG_INCLUDES.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/hlsl/hlsl_alias_intrinsics_gen.inc=	-gen-hlsl-alias-intrinsics

TBLGEN_RULES+=	tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc
TG_CMAKELISTS.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc=	clang/lib/Headers/CMakeLists.txt
TG_LINE.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc=	459
TG_GEN.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc=	clang-tblgen
TG_TD.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc=	${LLVM_SRC}/clang/include/clang/Basic/HLSLIntrinsics.td
TG_INCLUDES.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc= \
	${LLVM_SRC}/clang/lib/Headers \
	${LLVM_SRC}/clang/include/clang/Basic
TG_ARGS.tools/clang/lib/Headers/hlsl/hlsl_inline_intrinsics_gen.inc=	-gen-hlsl-inline-intrinsics

TBLGEN_RULES+=	tools/clang/lib/Sema/OpenCLBuiltins.inc
TG_CMAKELISTS.tools/clang/lib/Sema/OpenCLBuiltins.inc=	clang/lib/Sema/CMakeLists.txt
TG_LINE.tools/clang/lib/Sema/OpenCLBuiltins.inc=	11
TG_GEN.tools/clang/lib/Sema/OpenCLBuiltins.inc=	clang-tblgen
TG_TD.tools/clang/lib/Sema/OpenCLBuiltins.inc=	${LLVM_SRC}/clang/lib/Sema/OpenCLBuiltins.td
TG_INCLUDES.tools/clang/lib/Sema/OpenCLBuiltins.inc=	${LLVM_SRC}/clang/lib/Sema
TG_ARGS.tools/clang/lib/Sema/OpenCLBuiltins.inc=	-gen-clang-opencl-builtins
TG_TARGET.tools/clang/lib/Sema/OpenCLBuiltins.inc=	ClangOpenCLBuiltinsImpl

TBLGEN_RULES+=	tools/lld/ELF/Options.inc
TG_CMAKELISTS.tools/lld/ELF/Options.inc=	lld/ELF/CMakeLists.txt
TG_LINE.tools/lld/ELF/Options.inc=	2
TG_GEN.tools/lld/ELF/Options.inc=	llvm-tblgen
TG_TD.tools/lld/ELF/Options.inc=	${LLVM_SRC}/lld/ELF/Options.td
TG_INCLUDES.tools/lld/ELF/Options.inc=	${LLVM_SRC}/lld/ELF
TG_ARGS.tools/lld/ELF/Options.inc=	-gen-opt-parser-defs
TG_TARGET.tools/lld/ELF/Options.inc=	ELFOptionsTableGen

TBLGEN_RULES+=	include/llvm/Analysis/TargetLibraryInfo.inc
TG_CMAKELISTS.include/llvm/Analysis/TargetLibraryInfo.inc=	llvm/include/llvm/Analysis/CMakeLists.txt
TG_LINE.include/llvm/Analysis/TargetLibraryInfo.inc=	2
TG_GEN.include/llvm/Analysis/TargetLibraryInfo.inc=	llvm-min-tblgen
TG_TD.include/llvm/Analysis/TargetLibraryInfo.inc=	${LLVM_SRC}/llvm/include/llvm/Analysis/TargetLibraryInfo.td
TG_INCLUDES.include/llvm/Analysis/TargetLibraryInfo.inc=	${LLVM_SRC}/llvm/include/llvm/Analysis
TG_ARGS.include/llvm/Analysis/TargetLibraryInfo.inc=	-gen-target-library-info
TG_TARGET.include/llvm/Analysis/TargetLibraryInfo.inc=	analysis_gen

TBLGEN_RULES+=	include/llvm/CodeGen/GenVT.inc
TG_CMAKELISTS.include/llvm/CodeGen/GenVT.inc=	llvm/include/llvm/CodeGen/CMakeLists.txt
TG_LINE.include/llvm/CodeGen/GenVT.inc=	2
TG_GEN.include/llvm/CodeGen/GenVT.inc=	llvm-min-tblgen
TG_TD.include/llvm/CodeGen/GenVT.inc=	${LLVM_SRC}/llvm/include/llvm/CodeGen/ValueTypes.td
TG_INCLUDES.include/llvm/CodeGen/GenVT.inc=	${LLVM_SRC}/llvm/include/llvm/CodeGen
TG_ARGS.include/llvm/CodeGen/GenVT.inc=	-gen-vt
TG_TARGET.include/llvm/CodeGen/GenVT.inc=	vt_gen

TBLGEN_RULES+=	include/llvm/Frontend/OpenACC/ACC.h.inc
TG_CMAKELISTS.include/llvm/Frontend/OpenACC/ACC.h.inc=	llvm/include/llvm/Frontend/OpenACC/CMakeLists.txt
TG_LINE.include/llvm/Frontend/OpenACC/ACC.h.inc=	2
TG_GEN.include/llvm/Frontend/OpenACC/ACC.h.inc=	llvm-min-tblgen
TG_TD.include/llvm/Frontend/OpenACC/ACC.h.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenACC/ACC.td
TG_INCLUDES.include/llvm/Frontend/OpenACC/ACC.h.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenACC
TG_ARGS.include/llvm/Frontend/OpenACC/ACC.h.inc=	--gen-directive-decl
TG_TARGET.include/llvm/Frontend/OpenACC/ACC.h.inc=	acc_gen

TBLGEN_RULES+=	include/llvm/Frontend/OpenACC/ACC.inc
TG_CMAKELISTS.include/llvm/Frontend/OpenACC/ACC.inc=	llvm/include/llvm/Frontend/OpenACC/CMakeLists.txt
TG_LINE.include/llvm/Frontend/OpenACC/ACC.inc=	3
TG_GEN.include/llvm/Frontend/OpenACC/ACC.inc=	llvm-min-tblgen
TG_TD.include/llvm/Frontend/OpenACC/ACC.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenACC/ACC.td
TG_INCLUDES.include/llvm/Frontend/OpenACC/ACC.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenACC
TG_ARGS.include/llvm/Frontend/OpenACC/ACC.inc=	--gen-directive-impl
TG_TARGET.include/llvm/Frontend/OpenACC/ACC.inc=	acc_gen

TBLGEN_RULES+=	include/llvm/Frontend/OpenMP/OMP.h.inc
TG_CMAKELISTS.include/llvm/Frontend/OpenMP/OMP.h.inc=	llvm/include/llvm/Frontend/OpenMP/CMakeLists.txt
TG_LINE.include/llvm/Frontend/OpenMP/OMP.h.inc=	2
TG_GEN.include/llvm/Frontend/OpenMP/OMP.h.inc=	llvm-min-tblgen
TG_TD.include/llvm/Frontend/OpenMP/OMP.h.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenMP/OMP.td
TG_INCLUDES.include/llvm/Frontend/OpenMP/OMP.h.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenMP
TG_ARGS.include/llvm/Frontend/OpenMP/OMP.h.inc=	--gen-directive-decl
TG_TARGET.include/llvm/Frontend/OpenMP/OMP.h.inc=	omp_gen

TBLGEN_RULES+=	include/llvm/Frontend/OpenMP/OMP.inc
TG_CMAKELISTS.include/llvm/Frontend/OpenMP/OMP.inc=	llvm/include/llvm/Frontend/OpenMP/CMakeLists.txt
TG_LINE.include/llvm/Frontend/OpenMP/OMP.inc=	3
TG_GEN.include/llvm/Frontend/OpenMP/OMP.inc=	llvm-min-tblgen
TG_TD.include/llvm/Frontend/OpenMP/OMP.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenMP/OMP.td
TG_INCLUDES.include/llvm/Frontend/OpenMP/OMP.inc=	${LLVM_SRC}/llvm/include/llvm/Frontend/OpenMP
TG_ARGS.include/llvm/Frontend/OpenMP/OMP.inc=	--gen-directive-impl
TG_TARGET.include/llvm/Frontend/OpenMP/OMP.inc=	omp_gen

TBLGEN_RULES+=	include/llvm/IR/Attributes.inc
TG_CMAKELISTS.include/llvm/IR/Attributes.inc=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/Attributes.inc=	2
TG_GEN.include/llvm/IR/Attributes.inc=	llvm-min-tblgen
TG_TD.include/llvm/IR/Attributes.inc=	${LLVM_SRC}/llvm/include/llvm/IR/Attributes.td
TG_INCLUDES.include/llvm/IR/Attributes.inc=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/Attributes.inc=	-gen-attrs
TG_TARGET.include/llvm/IR/Attributes.inc=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/RuntimeLibcalls.inc
TG_CMAKELISTS.include/llvm/IR/RuntimeLibcalls.inc=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/RuntimeLibcalls.inc=	5
TG_GEN.include/llvm/IR/RuntimeLibcalls.inc=	llvm-min-tblgen
TG_TD.include/llvm/IR/RuntimeLibcalls.inc=	${LLVM_SRC}/llvm/include/llvm/IR/RuntimeLibcalls.td
TG_INCLUDES.include/llvm/IR/RuntimeLibcalls.inc=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/RuntimeLibcalls.inc=	-gen-runtime-libcalls
TG_TARGET.include/llvm/IR/RuntimeLibcalls.inc=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicImpl.inc
TG_CMAKELISTS.include/llvm/IR/IntrinsicImpl.inc=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicImpl.inc=	8
TG_GEN.include/llvm/IR/IntrinsicImpl.inc=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicImpl.inc=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicImpl.inc=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicImpl.inc=	-gen-intrinsic-impl
TG_TARGET.include/llvm/IR/IntrinsicImpl.inc=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicEnums.inc
TG_CMAKELISTS.include/llvm/IR/IntrinsicEnums.inc=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicEnums.inc=	9
TG_GEN.include/llvm/IR/IntrinsicEnums.inc=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicEnums.inc=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicEnums.inc=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicEnums.inc=	-gen-intrinsic-enums
TG_TARGET.include/llvm/IR/IntrinsicEnums.inc=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsAArch64.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsAArch64.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsAArch64.h=	10
TG_GEN.include/llvm/IR/IntrinsicsAArch64.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsAArch64.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsAArch64.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsAArch64.h=	-gen-intrinsic-enums -intrinsic-prefix=aarch64
TG_TARGET.include/llvm/IR/IntrinsicsAArch64.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsAMDGPU.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsAMDGPU.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsAMDGPU.h=	11
TG_GEN.include/llvm/IR/IntrinsicsAMDGPU.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsAMDGPU.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsAMDGPU.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsAMDGPU.h=	-gen-intrinsic-enums -intrinsic-prefix=amdgcn
TG_TARGET.include/llvm/IR/IntrinsicsAMDGPU.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsARM.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsARM.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsARM.h=	12
TG_GEN.include/llvm/IR/IntrinsicsARM.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsARM.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsARM.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsARM.h=	-gen-intrinsic-enums -intrinsic-prefix=arm
TG_TARGET.include/llvm/IR/IntrinsicsARM.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsAVR.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsAVR.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsAVR.h=	13
TG_GEN.include/llvm/IR/IntrinsicsAVR.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsAVR.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsAVR.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsAVR.h=	-gen-intrinsic-enums -intrinsic-prefix=avr
TG_TARGET.include/llvm/IR/IntrinsicsAVR.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsBPF.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsBPF.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsBPF.h=	14
TG_GEN.include/llvm/IR/IntrinsicsBPF.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsBPF.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsBPF.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsBPF.h=	-gen-intrinsic-enums -intrinsic-prefix=bpf
TG_TARGET.include/llvm/IR/IntrinsicsBPF.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsDirectX.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsDirectX.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsDirectX.h=	15
TG_GEN.include/llvm/IR/IntrinsicsDirectX.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsDirectX.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsDirectX.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsDirectX.h=	-gen-intrinsic-enums -intrinsic-prefix=dx
TG_TARGET.include/llvm/IR/IntrinsicsDirectX.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsHexagon.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsHexagon.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsHexagon.h=	16
TG_GEN.include/llvm/IR/IntrinsicsHexagon.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsHexagon.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsHexagon.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsHexagon.h=	-gen-intrinsic-enums -intrinsic-prefix=hexagon
TG_TARGET.include/llvm/IR/IntrinsicsHexagon.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsLoongArch.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsLoongArch.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsLoongArch.h=	17
TG_GEN.include/llvm/IR/IntrinsicsLoongArch.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsLoongArch.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsLoongArch.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsLoongArch.h=	-gen-intrinsic-enums -intrinsic-prefix=loongarch
TG_TARGET.include/llvm/IR/IntrinsicsLoongArch.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsMips.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsMips.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsMips.h=	18
TG_GEN.include/llvm/IR/IntrinsicsMips.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsMips.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsMips.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsMips.h=	-gen-intrinsic-enums -intrinsic-prefix=mips
TG_TARGET.include/llvm/IR/IntrinsicsMips.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsNVPTX.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsNVPTX.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsNVPTX.h=	19
TG_GEN.include/llvm/IR/IntrinsicsNVPTX.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsNVPTX.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsNVPTX.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsNVPTX.h=	-gen-intrinsic-enums -intrinsic-prefix=nvvm
TG_TARGET.include/llvm/IR/IntrinsicsNVPTX.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsPowerPC.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsPowerPC.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsPowerPC.h=	20
TG_GEN.include/llvm/IR/IntrinsicsPowerPC.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsPowerPC.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsPowerPC.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsPowerPC.h=	-gen-intrinsic-enums -intrinsic-prefix=ppc
TG_TARGET.include/llvm/IR/IntrinsicsPowerPC.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsR600.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsR600.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsR600.h=	21
TG_GEN.include/llvm/IR/IntrinsicsR600.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsR600.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsR600.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsR600.h=	-gen-intrinsic-enums -intrinsic-prefix=r600
TG_TARGET.include/llvm/IR/IntrinsicsR600.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsRISCV.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsRISCV.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsRISCV.h=	22
TG_GEN.include/llvm/IR/IntrinsicsRISCV.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsRISCV.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsRISCV.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsRISCV.h=	-gen-intrinsic-enums -intrinsic-prefix=riscv
TG_TARGET.include/llvm/IR/IntrinsicsRISCV.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsSPIRV.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsSPIRV.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsSPIRV.h=	23
TG_GEN.include/llvm/IR/IntrinsicsSPIRV.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsSPIRV.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsSPIRV.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsSPIRV.h=	-gen-intrinsic-enums -intrinsic-prefix=spv
TG_TARGET.include/llvm/IR/IntrinsicsSPIRV.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsS390.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsS390.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsS390.h=	24
TG_GEN.include/llvm/IR/IntrinsicsS390.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsS390.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsS390.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsS390.h=	-gen-intrinsic-enums -intrinsic-prefix=s390
TG_TARGET.include/llvm/IR/IntrinsicsS390.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsWebAssembly.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsWebAssembly.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsWebAssembly.h=	25
TG_GEN.include/llvm/IR/IntrinsicsWebAssembly.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsWebAssembly.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsWebAssembly.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsWebAssembly.h=	-gen-intrinsic-enums -intrinsic-prefix=wasm
TG_TARGET.include/llvm/IR/IntrinsicsWebAssembly.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsX86.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsX86.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsX86.h=	26
TG_GEN.include/llvm/IR/IntrinsicsX86.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsX86.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsX86.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsX86.h=	-gen-intrinsic-enums -intrinsic-prefix=x86
TG_TARGET.include/llvm/IR/IntrinsicsX86.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsXCore.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsXCore.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsXCore.h=	27
TG_GEN.include/llvm/IR/IntrinsicsXCore.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsXCore.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsXCore.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsXCore.h=	-gen-intrinsic-enums -intrinsic-prefix=xcore
TG_TARGET.include/llvm/IR/IntrinsicsXCore.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/IR/IntrinsicsVE.h
TG_CMAKELISTS.include/llvm/IR/IntrinsicsVE.h=	llvm/include/llvm/IR/CMakeLists.txt
TG_LINE.include/llvm/IR/IntrinsicsVE.h=	28
TG_GEN.include/llvm/IR/IntrinsicsVE.h=	llvm-min-tblgen
TG_TD.include/llvm/IR/IntrinsicsVE.h=	${LLVM_SRC}/llvm/include/llvm/IR/Intrinsics.td
TG_INCLUDES.include/llvm/IR/IntrinsicsVE.h=	${LLVM_SRC}/llvm/include/llvm/IR
TG_ARGS.include/llvm/IR/IntrinsicsVE.h=	-gen-intrinsic-enums -intrinsic-prefix=ve
TG_TARGET.include/llvm/IR/IntrinsicsVE.h=	intrinsics_gen

TBLGEN_RULES+=	include/llvm/TargetParser/ARMTargetParserDef.inc
TG_CMAKELISTS.include/llvm/TargetParser/ARMTargetParserDef.inc=	llvm/include/llvm/TargetParser/CMakeLists.txt
TG_LINE.include/llvm/TargetParser/ARMTargetParserDef.inc=	2
TG_GEN.include/llvm/TargetParser/ARMTargetParserDef.inc=	llvm-min-tblgen
TG_TD.include/llvm/TargetParser/ARMTargetParserDef.inc=	${LLVM_SRC}/llvm/lib/Target/ARM/ARM.td
TG_INCLUDES.include/llvm/TargetParser/ARMTargetParserDef.inc= \
	${LLVM_SRC}/llvm/include/llvm/TargetParser \
	${LLVM_SRC}/llvm/lib/Target/ARM
TG_ARGS.include/llvm/TargetParser/ARMTargetParserDef.inc=	-gen-arm-target-def
TG_TARGET.include/llvm/TargetParser/ARMTargetParserDef.inc=	target_parser_gen

TBLGEN_RULES+=	include/llvm/TargetParser/AArch64TargetParserDef.inc
TG_CMAKELISTS.include/llvm/TargetParser/AArch64TargetParserDef.inc=	llvm/include/llvm/TargetParser/CMakeLists.txt
TG_LINE.include/llvm/TargetParser/AArch64TargetParserDef.inc=	5
TG_GEN.include/llvm/TargetParser/AArch64TargetParserDef.inc=	llvm-min-tblgen
TG_TD.include/llvm/TargetParser/AArch64TargetParserDef.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.include/llvm/TargetParser/AArch64TargetParserDef.inc= \
	${LLVM_SRC}/llvm/include/llvm/TargetParser \
	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.include/llvm/TargetParser/AArch64TargetParserDef.inc=	-gen-arm-target-def
TG_TARGET.include/llvm/TargetParser/AArch64TargetParserDef.inc=	target_parser_gen

TBLGEN_RULES+=	include/llvm/TargetParser/RISCVTargetParserDef.inc
TG_CMAKELISTS.include/llvm/TargetParser/RISCVTargetParserDef.inc=	llvm/include/llvm/TargetParser/CMakeLists.txt
TG_LINE.include/llvm/TargetParser/RISCVTargetParserDef.inc=	8
TG_GEN.include/llvm/TargetParser/RISCVTargetParserDef.inc=	llvm-min-tblgen
TG_TD.include/llvm/TargetParser/RISCVTargetParserDef.inc=	${LLVM_SRC}/llvm/lib/Target/RISCV/RISCV.td
TG_INCLUDES.include/llvm/TargetParser/RISCVTargetParserDef.inc= \
	${LLVM_SRC}/llvm/include/llvm/TargetParser \
	${LLVM_SRC}/llvm/lib/Target/RISCV
TG_ARGS.include/llvm/TargetParser/RISCVTargetParserDef.inc=	-gen-riscv-target-def
TG_TARGET.include/llvm/TargetParser/RISCVTargetParserDef.inc=	target_parser_gen

TBLGEN_RULES+=	include/llvm/TargetParser/PPCGenTargetFeatures.inc
TG_CMAKELISTS.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	llvm/include/llvm/TargetParser/CMakeLists.txt
TG_LINE.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	11
TG_GEN.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	llvm-min-tblgen
TG_TD.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	${LLVM_SRC}/llvm/lib/Target/PowerPC/PPC.td
TG_INCLUDES.include/llvm/TargetParser/PPCGenTargetFeatures.inc= \
	${LLVM_SRC}/llvm/include/llvm/TargetParser \
	${LLVM_SRC}/llvm/lib/Target/PowerPC
TG_ARGS.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	-gen-target-features
TG_TARGET.include/llvm/TargetParser/PPCGenTargetFeatures.inc=	target_parser_gen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenAsmMatcher.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	5
TG_GEN.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	-gen-asm-matcher
TG_TARGET.lib/Target/AArch64/AArch64GenAsmMatcher.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenAsmWriter.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenAsmWriter.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenAsmWriter.inc=	6
TG_GEN.lib/Target/AArch64/AArch64GenAsmWriter.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenAsmWriter.inc=	-gen-asm-writer
TG_TARGET.lib/Target/AArch64/AArch64GenAsmWriter.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenAsmWriter1.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	7
TG_GEN.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	-gen-asm-writer -asmwriternum=1
TG_TARGET.lib/Target/AArch64/AArch64GenAsmWriter1.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenCallingConv.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenCallingConv.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenCallingConv.inc=	8
TG_GEN.lib/Target/AArch64/AArch64GenCallingConv.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenCallingConv.inc=	-gen-callingconv
TG_TARGET.lib/Target/AArch64/AArch64GenCallingConv.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenDAGISel.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenDAGISel.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenDAGISel.inc=	9
TG_GEN.lib/Target/AArch64/AArch64GenDAGISel.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenDAGISel.inc=	-gen-dag-isel
TG_TARGET.lib/Target/AArch64/AArch64GenDAGISel.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenDisassemblerTables.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	10
TG_GEN.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	-gen-disassembler
TG_TARGET.lib/Target/AArch64/AArch64GenDisassemblerTables.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenFastISel.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenFastISel.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenFastISel.inc=	11
TG_GEN.lib/Target/AArch64/AArch64GenFastISel.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenFastISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenFastISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenFastISel.inc=	-gen-fast-isel
TG_TARGET.lib/Target/AArch64/AArch64GenFastISel.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenGlobalISel.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenGlobalISel.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenGlobalISel.inc=	12
TG_GEN.lib/Target/AArch64/AArch64GenGlobalISel.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenGlobalISel.inc=	-gen-global-isel -gisel-extended-llt
TG_TARGET.lib/Target/AArch64/AArch64GenGlobalISel.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	13
TG_GEN.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="AArch64O0PreLegalizerCombiner"
TG_TARGET.lib/Target/AArch64/AArch64GenO0PreLegalizeGICombiner.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	15
TG_GEN.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="AArch64PreLegalizerCombiner"
TG_TARGET.lib/Target/AArch64/AArch64GenPreLegalizeGICombiner.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	17
TG_GEN.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="AArch64PostLegalizerCombiner"
TG_TARGET.lib/Target/AArch64/AArch64GenPostLegalizeGICombiner.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	19
TG_GEN.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	-gen-global-isel-combiner -combiners="AArch64PostLegalizerLowering"
TG_TARGET.lib/Target/AArch64/AArch64GenPostLegalizeGILowering.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenInstrInfo.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenInstrInfo.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenInstrInfo.inc=	21
TG_GEN.lib/Target/AArch64/AArch64GenInstrInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenInstrInfo.inc=	-gen-instr-info
TG_TARGET.lib/Target/AArch64/AArch64GenInstrInfo.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenMCCodeEmitter.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	22
TG_GEN.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	-gen-emitter
TG_TARGET.lib/Target/AArch64/AArch64GenMCCodeEmitter.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenMCPseudoLowering.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	23
TG_GEN.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	-gen-pseudo-lowering
TG_TARGET.lib/Target/AArch64/AArch64GenMCPseudoLowering.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenRegisterBank.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenRegisterBank.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenRegisterBank.inc=	24
TG_GEN.lib/Target/AArch64/AArch64GenRegisterBank.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenRegisterBank.inc=	-gen-register-bank
TG_TARGET.lib/Target/AArch64/AArch64GenRegisterBank.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenRegisterInfo.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	25
TG_GEN.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	-gen-register-info
TG_TARGET.lib/Target/AArch64/AArch64GenRegisterInfo.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenSDNodeInfo.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	26
TG_GEN.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	-gen-sd-node-info
TG_TARGET.lib/Target/AArch64/AArch64GenSDNodeInfo.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenSubtargetInfo.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	27
TG_GEN.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	-gen-subtarget
TG_TARGET.lib/Target/AArch64/AArch64GenSubtargetInfo.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenSystemOperands.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenSystemOperands.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenSystemOperands.inc=	28
TG_GEN.lib/Target/AArch64/AArch64GenSystemOperands.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenSystemOperands.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenSystemOperands.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenSystemOperands.inc=	-gen-searchable-tables
TG_TARGET.lib/Target/AArch64/AArch64GenSystemOperands.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AArch64/AArch64GenExegesis.inc
TG_CMAKELISTS.lib/Target/AArch64/AArch64GenExegesis.inc=	llvm/lib/Target/AArch64/CMakeLists.txt
TG_LINE.lib/Target/AArch64/AArch64GenExegesis.inc=	29
TG_GEN.lib/Target/AArch64/AArch64GenExegesis.inc=	llvm-tblgen
TG_TD.lib/Target/AArch64/AArch64GenExegesis.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64/AArch64.td
TG_INCLUDES.lib/Target/AArch64/AArch64GenExegesis.inc=	${LLVM_SRC}/llvm/lib/Target/AArch64
TG_ARGS.lib/Target/AArch64/AArch64GenExegesis.inc=	-gen-exegesis
TG_TARGET.lib/Target/AArch64/AArch64GenExegesis.inc=	AArch64CommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	5
TG_GEN.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	-gen-asm-matcher
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenAsmMatcher.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	6
TG_GEN.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	-gen-asm-writer
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenAsmWriter.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenCallingConv.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	7
TG_GEN.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	-gen-callingconv
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenCallingConv.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenDAGISel.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	8
TG_GEN.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	-gen-dag-isel
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenDAGISel.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	9
TG_GEN.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	-gen-disassembler --specialize-decoders-per-bitwidth -ignore-non-decodable-operands -ignore-fully-defined-operands
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenDisassemblerTables.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	13
TG_GEN.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	-gen-instr-info
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenInstrInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	14
TG_GEN.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	-gen-emitter
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenMCCodeEmitter.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	15
TG_GEN.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	-gen-pseudo-lowering
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenMCPseudoLowering.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	16
TG_GEN.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	-gen-register-bank
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenRegisterBank.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	17
TG_GEN.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	-gen-register-info
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenRegisterInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	18
TG_GEN.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	-gen-sd-node-info
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenSDNodeInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	19
TG_GEN.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	-gen-searchable-tables
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenSearchableTables.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	20
TG_GEN.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPU.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	-gen-subtarget
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenSubtargetInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	23
TG_GEN.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPUGISel.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	-gen-global-isel -gisel-extended-llt
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenGlobalISel.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	24
TG_GEN.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPUGISel.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="AMDGPUPreLegalizerCombiner" -gisel-extended-llt
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenPreLegalizeGICombiner.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	26
TG_GEN.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPUGISel.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="AMDGPUPostLegalizerCombiner" -gisel-extended-llt
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenPostLegalizeGICombiner.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc
TG_CMAKELISTS.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	28
TG_GEN.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/AMDGPUGISel.td
TG_INCLUDES.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	-gen-global-isel-combiner -combiners="AMDGPURegBankCombiner" -gisel-extended-llt
TG_TARGET.lib/Target/AMDGPU/AMDGPUGenRegBankGICombiner.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenAsmWriter.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenAsmWriter.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenAsmWriter.inc=	32
TG_GEN.lib/Target/AMDGPU/R600GenAsmWriter.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenAsmWriter.inc=	-gen-asm-writer
TG_TARGET.lib/Target/AMDGPU/R600GenAsmWriter.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenCallingConv.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenCallingConv.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenCallingConv.inc=	33
TG_GEN.lib/Target/AMDGPU/R600GenCallingConv.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenCallingConv.inc=	-gen-callingconv
TG_TARGET.lib/Target/AMDGPU/R600GenCallingConv.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenDAGISel.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenDAGISel.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenDAGISel.inc=	34
TG_GEN.lib/Target/AMDGPU/R600GenDAGISel.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenDAGISel.inc=	-gen-dag-isel
TG_TARGET.lib/Target/AMDGPU/R600GenDAGISel.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenDFAPacketizer.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	35
TG_GEN.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	-gen-dfa-packetizer
TG_TARGET.lib/Target/AMDGPU/R600GenDFAPacketizer.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenInstrInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenInstrInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenInstrInfo.inc=	36
TG_GEN.lib/Target/AMDGPU/R600GenInstrInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenInstrInfo.inc=	-gen-instr-info
TG_TARGET.lib/Target/AMDGPU/R600GenInstrInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenMCCodeEmitter.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	37
TG_GEN.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	-gen-emitter
TG_TARGET.lib/Target/AMDGPU/R600GenMCCodeEmitter.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenRegisterInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	38
TG_GEN.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	-gen-register-info
TG_TARGET.lib/Target/AMDGPU/R600GenRegisterInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/AMDGPU/R600GenSubtargetInfo.inc
TG_CMAKELISTS.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	llvm/lib/Target/AMDGPU/CMakeLists.txt
TG_LINE.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	39
TG_GEN.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	llvm-tblgen
TG_TD.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU/R600.td
TG_INCLUDES.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/AMDGPU
TG_ARGS.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	-gen-subtarget
TG_TARGET.lib/Target/AMDGPU/R600GenSubtargetInfo.inc=	AMDGPUCommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenAsmMatcher.inc
TG_CMAKELISTS.lib/Target/X86/X86GenAsmMatcher.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenAsmMatcher.inc=	5
TG_GEN.lib/Target/X86/X86GenAsmMatcher.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenAsmMatcher.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenAsmMatcher.inc=	-gen-asm-matcher
TG_TARGET.lib/Target/X86/X86GenAsmMatcher.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenAsmWriter.inc
TG_CMAKELISTS.lib/Target/X86/X86GenAsmWriter.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenAsmWriter.inc=	6
TG_GEN.lib/Target/X86/X86GenAsmWriter.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenAsmWriter.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenAsmWriter.inc=	-gen-asm-writer
TG_TARGET.lib/Target/X86/X86GenAsmWriter.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenAsmWriter1.inc
TG_CMAKELISTS.lib/Target/X86/X86GenAsmWriter1.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenAsmWriter1.inc=	7
TG_GEN.lib/Target/X86/X86GenAsmWriter1.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenAsmWriter1.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenAsmWriter1.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenAsmWriter1.inc=	-gen-asm-writer -asmwriternum=1
TG_TARGET.lib/Target/X86/X86GenAsmWriter1.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenCallingConv.inc
TG_CMAKELISTS.lib/Target/X86/X86GenCallingConv.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenCallingConv.inc=	8
TG_GEN.lib/Target/X86/X86GenCallingConv.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenCallingConv.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenCallingConv.inc=	-gen-callingconv
TG_TARGET.lib/Target/X86/X86GenCallingConv.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenDAGISel.inc
TG_CMAKELISTS.lib/Target/X86/X86GenDAGISel.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenDAGISel.inc=	9
TG_GEN.lib/Target/X86/X86GenDAGISel.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenDAGISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenDAGISel.inc=	-gen-dag-isel
TG_TARGET.lib/Target/X86/X86GenDAGISel.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenDisassemblerTables.inc
TG_CMAKELISTS.lib/Target/X86/X86GenDisassemblerTables.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenDisassemblerTables.inc=	10
TG_GEN.lib/Target/X86/X86GenDisassemblerTables.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenDisassemblerTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenDisassemblerTables.inc=	-gen-disassembler
TG_TARGET.lib/Target/X86/X86GenDisassemblerTables.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenInstrMapping.inc
TG_CMAKELISTS.lib/Target/X86/X86GenInstrMapping.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenInstrMapping.inc=	11
TG_GEN.lib/Target/X86/X86GenInstrMapping.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenInstrMapping.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenInstrMapping.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenInstrMapping.inc=	-gen-x86-instr-mapping
TG_TARGET.lib/Target/X86/X86GenInstrMapping.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenExegesis.inc
TG_CMAKELISTS.lib/Target/X86/X86GenExegesis.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenExegesis.inc=	12
TG_GEN.lib/Target/X86/X86GenExegesis.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenExegesis.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenExegesis.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenExegesis.inc=	-gen-exegesis
TG_TARGET.lib/Target/X86/X86GenExegesis.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenFastISel.inc
TG_CMAKELISTS.lib/Target/X86/X86GenFastISel.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenFastISel.inc=	13
TG_GEN.lib/Target/X86/X86GenFastISel.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenFastISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenFastISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenFastISel.inc=	-gen-fast-isel
TG_TARGET.lib/Target/X86/X86GenFastISel.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenGlobalISel.inc
TG_CMAKELISTS.lib/Target/X86/X86GenGlobalISel.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenGlobalISel.inc=	14
TG_GEN.lib/Target/X86/X86GenGlobalISel.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenGlobalISel.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenGlobalISel.inc=	-gen-global-isel
TG_TARGET.lib/Target/X86/X86GenGlobalISel.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenInstrInfo.inc
TG_CMAKELISTS.lib/Target/X86/X86GenInstrInfo.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenInstrInfo.inc=	15
TG_GEN.lib/Target/X86/X86GenInstrInfo.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenInstrInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenInstrInfo.inc=	-gen-instr-info -instr-info-expand-mi-operand-info=0
TG_TARGET.lib/Target/X86/X86GenInstrInfo.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenMnemonicTables.inc
TG_CMAKELISTS.lib/Target/X86/X86GenMnemonicTables.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenMnemonicTables.inc=	17
TG_GEN.lib/Target/X86/X86GenMnemonicTables.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenMnemonicTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenMnemonicTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenMnemonicTables.inc=	-gen-x86-mnemonic-tables -asmwriternum=1
TG_TARGET.lib/Target/X86/X86GenMnemonicTables.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenRegisterBank.inc
TG_CMAKELISTS.lib/Target/X86/X86GenRegisterBank.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenRegisterBank.inc=	18
TG_GEN.lib/Target/X86/X86GenRegisterBank.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenRegisterBank.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenRegisterBank.inc=	-gen-register-bank
TG_TARGET.lib/Target/X86/X86GenRegisterBank.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenRegisterInfo.inc
TG_CMAKELISTS.lib/Target/X86/X86GenRegisterInfo.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenRegisterInfo.inc=	19
TG_GEN.lib/Target/X86/X86GenRegisterInfo.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenRegisterInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenRegisterInfo.inc=	-gen-register-info
TG_TARGET.lib/Target/X86/X86GenRegisterInfo.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenSDNodeInfo.inc
TG_CMAKELISTS.lib/Target/X86/X86GenSDNodeInfo.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenSDNodeInfo.inc=	20
TG_GEN.lib/Target/X86/X86GenSDNodeInfo.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenSDNodeInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenSDNodeInfo.inc=	-gen-sd-node-info
TG_TARGET.lib/Target/X86/X86GenSDNodeInfo.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenSubtargetInfo.inc
TG_CMAKELISTS.lib/Target/X86/X86GenSubtargetInfo.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenSubtargetInfo.inc=	21
TG_GEN.lib/Target/X86/X86GenSubtargetInfo.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenSubtargetInfo.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenSubtargetInfo.inc=	-gen-subtarget
TG_TARGET.lib/Target/X86/X86GenSubtargetInfo.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenFoldTables.inc
TG_CMAKELISTS.lib/Target/X86/X86GenFoldTables.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenFoldTables.inc=	22
TG_GEN.lib/Target/X86/X86GenFoldTables.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenFoldTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenFoldTables.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenFoldTables.inc=	-gen-x86-fold-tables -asmwriternum=1
TG_TARGET.lib/Target/X86/X86GenFoldTables.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenPreLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	23
TG_GEN.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="X86PreLegalizerCombiner"
TG_TARGET.lib/Target/X86/X86GenPreLegalizeGICombiner.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/Target/X86/X86GenPostLegalizeGICombiner.inc
TG_CMAKELISTS.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	llvm/lib/Target/X86/CMakeLists.txt
TG_LINE.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	25
TG_GEN.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	llvm-tblgen
TG_TD.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/X86/X86.td
TG_INCLUDES.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	${LLVM_SRC}/llvm/lib/Target/X86
TG_ARGS.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	-gen-global-isel-combiner -combiners="X86PostLegalizerCombiner"
TG_TARGET.lib/Target/X86/X86GenPostLegalizeGICombiner.inc=	X86CommonTableGen

TBLGEN_RULES+=	lib/ToolDrivers/llvm-dlltool/Options.inc
TG_CMAKELISTS.lib/ToolDrivers/llvm-dlltool/Options.inc=	llvm/lib/ToolDrivers/llvm-dlltool/CMakeLists.txt
TG_LINE.lib/ToolDrivers/llvm-dlltool/Options.inc=	2
TG_GEN.lib/ToolDrivers/llvm-dlltool/Options.inc=	llvm-tblgen
TG_TD.lib/ToolDrivers/llvm-dlltool/Options.inc=	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-dlltool/Options.td
TG_INCLUDES.lib/ToolDrivers/llvm-dlltool/Options.inc=	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-dlltool
TG_ARGS.lib/ToolDrivers/llvm-dlltool/Options.inc=	-gen-opt-parser-defs
TG_TARGET.lib/ToolDrivers/llvm-dlltool/Options.inc=	DllOptionsTableGen

TBLGEN_RULES+=	lib/ToolDrivers/llvm-lib/Options.inc
TG_CMAKELISTS.lib/ToolDrivers/llvm-lib/Options.inc=	llvm/lib/ToolDrivers/llvm-lib/CMakeLists.txt
TG_LINE.lib/ToolDrivers/llvm-lib/Options.inc=	10
TG_GEN.lib/ToolDrivers/llvm-lib/Options.inc=	llvm-tblgen
TG_TD.lib/ToolDrivers/llvm-lib/Options.inc=	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-lib/Options.td
TG_INCLUDES.lib/ToolDrivers/llvm-lib/Options.inc=	${LLVM_SRC}/llvm/lib/ToolDrivers/llvm-lib
TG_ARGS.lib/ToolDrivers/llvm-lib/Options.inc=	-gen-opt-parser-defs
TG_TARGET.lib/ToolDrivers/llvm-lib/Options.inc=	LibOptionsTableGen

TBLGEN_RULES+=	tools/llvm-cxxfilt/Opts.inc
TG_CMAKELISTS.tools/llvm-cxxfilt/Opts.inc=	llvm/tools/llvm-cxxfilt/CMakeLists.txt
TG_LINE.tools/llvm-cxxfilt/Opts.inc=	9
TG_GEN.tools/llvm-cxxfilt/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-cxxfilt/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-cxxfilt/Opts.td
TG_INCLUDES.tools/llvm-cxxfilt/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-cxxfilt
TG_ARGS.tools/llvm-cxxfilt/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-cxxfilt/Opts.inc=	CxxfiltOptsTableGen

TBLGEN_RULES+=	tools/llvm-nm/Opts.inc
TG_CMAKELISTS.tools/llvm-nm/Opts.inc=	llvm/tools/llvm-nm/CMakeLists.txt
TG_LINE.tools/llvm-nm/Opts.inc=	17
TG_GEN.tools/llvm-nm/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-nm/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-nm/Opts.td
TG_INCLUDES.tools/llvm-nm/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-nm
TG_ARGS.tools/llvm-nm/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-nm/Opts.inc=	NmOptsTableGen

TBLGEN_RULES+=	tools/llvm-objcopy/ObjcopyOpts.inc
TG_CMAKELISTS.tools/llvm-objcopy/ObjcopyOpts.inc=	llvm/tools/llvm-objcopy/CMakeLists.txt
TG_LINE.tools/llvm-objcopy/ObjcopyOpts.inc=	12
TG_GEN.tools/llvm-objcopy/ObjcopyOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objcopy/ObjcopyOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy/ObjcopyOpts.td
TG_INCLUDES.tools/llvm-objcopy/ObjcopyOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy
TG_ARGS.tools/llvm-objcopy/ObjcopyOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objcopy/ObjcopyOpts.inc=	ObjcopyOptsTableGen

TBLGEN_RULES+=	tools/llvm-objcopy/InstallNameToolOpts.inc
TG_CMAKELISTS.tools/llvm-objcopy/InstallNameToolOpts.inc=	llvm/tools/llvm-objcopy/CMakeLists.txt
TG_LINE.tools/llvm-objcopy/InstallNameToolOpts.inc=	16
TG_GEN.tools/llvm-objcopy/InstallNameToolOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objcopy/InstallNameToolOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy/InstallNameToolOpts.td
TG_INCLUDES.tools/llvm-objcopy/InstallNameToolOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy
TG_ARGS.tools/llvm-objcopy/InstallNameToolOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objcopy/InstallNameToolOpts.inc=	InstallNameToolOptsTableGen

TBLGEN_RULES+=	tools/llvm-objcopy/BitcodeStripOpts.inc
TG_CMAKELISTS.tools/llvm-objcopy/BitcodeStripOpts.inc=	llvm/tools/llvm-objcopy/CMakeLists.txt
TG_LINE.tools/llvm-objcopy/BitcodeStripOpts.inc=	20
TG_GEN.tools/llvm-objcopy/BitcodeStripOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objcopy/BitcodeStripOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy/BitcodeStripOpts.td
TG_INCLUDES.tools/llvm-objcopy/BitcodeStripOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy
TG_ARGS.tools/llvm-objcopy/BitcodeStripOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objcopy/BitcodeStripOpts.inc=	BitcodeStripOptsTableGen

TBLGEN_RULES+=	tools/llvm-objcopy/StripOpts.inc
TG_CMAKELISTS.tools/llvm-objcopy/StripOpts.inc=	llvm/tools/llvm-objcopy/CMakeLists.txt
TG_LINE.tools/llvm-objcopy/StripOpts.inc=	24
TG_GEN.tools/llvm-objcopy/StripOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objcopy/StripOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy/StripOpts.td
TG_INCLUDES.tools/llvm-objcopy/StripOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy
TG_ARGS.tools/llvm-objcopy/StripOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objcopy/StripOpts.inc=	StripOptsTableGen

TBLGEN_RULES+=	tools/llvm-objcopy/ExtractBundleEntryOpts.inc
TG_CMAKELISTS.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	llvm/tools/llvm-objcopy/CMakeLists.txt
TG_LINE.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	28
TG_GEN.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy/ExtractBundleEntryOpts.td
TG_INCLUDES.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objcopy
TG_ARGS.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objcopy/ExtractBundleEntryOpts.inc=	ExtractBundleEntryOptsTableGen

TBLGEN_RULES+=	tools/llvm-objdump/ObjdumpOpts.inc
TG_CMAKELISTS.tools/llvm-objdump/ObjdumpOpts.inc=	llvm/tools/llvm-objdump/CMakeLists.txt
TG_LINE.tools/llvm-objdump/ObjdumpOpts.inc=	20
TG_GEN.tools/llvm-objdump/ObjdumpOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objdump/ObjdumpOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objdump/ObjdumpOpts.td
TG_INCLUDES.tools/llvm-objdump/ObjdumpOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objdump
TG_ARGS.tools/llvm-objdump/ObjdumpOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objdump/ObjdumpOpts.inc=	ObjdumpOptsTableGen

TBLGEN_RULES+=	tools/llvm-objdump/OtoolOpts.inc
TG_CMAKELISTS.tools/llvm-objdump/OtoolOpts.inc=	llvm/tools/llvm-objdump/CMakeLists.txt
TG_LINE.tools/llvm-objdump/OtoolOpts.inc=	24
TG_GEN.tools/llvm-objdump/OtoolOpts.inc=	llvm-tblgen
TG_TD.tools/llvm-objdump/OtoolOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objdump/OtoolOpts.td
TG_INCLUDES.tools/llvm-objdump/OtoolOpts.inc=	${LLVM_SRC}/llvm/tools/llvm-objdump
TG_ARGS.tools/llvm-objdump/OtoolOpts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-objdump/OtoolOpts.inc=	OtoolOptsTableGen

TBLGEN_RULES+=	tools/llvm-readobj/Opts.inc
TG_CMAKELISTS.tools/llvm-readobj/Opts.inc=	llvm/tools/llvm-readobj/CMakeLists.txt
TG_LINE.tools/llvm-readobj/Opts.inc=	13
TG_GEN.tools/llvm-readobj/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-readobj/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-readobj/Opts.td
TG_INCLUDES.tools/llvm-readobj/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-readobj
TG_ARGS.tools/llvm-readobj/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-readobj/Opts.inc=	ReadobjOptsTableGen

TBLGEN_RULES+=	tools/llvm-size/Opts.inc
TG_CMAKELISTS.tools/llvm-size/Opts.inc=	llvm/tools/llvm-size/CMakeLists.txt
TG_LINE.tools/llvm-size/Opts.inc=	9
TG_GEN.tools/llvm-size/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-size/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-size/Opts.td
TG_INCLUDES.tools/llvm-size/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-size
TG_ARGS.tools/llvm-size/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-size/Opts.inc=	SizeOptsTableGen

TBLGEN_RULES+=	tools/llvm-strings/Opts.inc
TG_CMAKELISTS.tools/llvm-strings/Opts.inc=	llvm/tools/llvm-strings/CMakeLists.txt
TG_LINE.tools/llvm-strings/Opts.inc=	9
TG_GEN.tools/llvm-strings/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-strings/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-strings/Opts.td
TG_INCLUDES.tools/llvm-strings/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-strings
TG_ARGS.tools/llvm-strings/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-strings/Opts.inc=	StringsOptsTableGen

TBLGEN_RULES+=	tools/llvm-symbolizer/Opts.inc
TG_CMAKELISTS.tools/llvm-symbolizer/Opts.inc=	llvm/tools/llvm-symbolizer/CMakeLists.txt
TG_LINE.tools/llvm-symbolizer/Opts.inc=	7
TG_GEN.tools/llvm-symbolizer/Opts.inc=	llvm-tblgen
TG_TD.tools/llvm-symbolizer/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-symbolizer/Opts.td
TG_INCLUDES.tools/llvm-symbolizer/Opts.inc=	${LLVM_SRC}/llvm/tools/llvm-symbolizer
TG_ARGS.tools/llvm-symbolizer/Opts.inc=	-gen-opt-parser-defs
TG_TARGET.tools/llvm-symbolizer/Opts.inc=	SymbolizerOptsTableGen
