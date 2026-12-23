#!/usr/bin/env python3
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

"""Andromeda LLVM import: CMake build-graph extraction (maintenance tool).

Origin: M01-LLVM-B, logic
unchanged.  Reads every CMakeLists.txt from the verified upstream archive
(never from the reduced tree), expands set()/list(APPEND) variables in link
declarations and skips appends inside if() blocks that test a disabled
option.  Other if() conditions are not evaluated, so the graph
over-approximates the dependencies of one configuration.

Usage: cmake_graph.py ARCHIVE.zip ARCHIVE_SHA256 INVENTORY.csv OUT_DIR
           [ROOT_SPEC ...]

INVENTORY.csv is the archive inventory written by inventory.py.  Writes
OUT_DIR/cmake-nodes.json and OUT_DIR/cmake-tablegen.csv and, for each
ROOT_SPEC "label=node,node,...[@TARGETS]", OUT_DIR/closure-<label>.json.
The CMake files are read as data; CMake itself is never run.
"""
import csv
import json
import os
import re
import sys
import hashlib
import zipfile
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TREE = ROOT / 'usr/src/contrib/llvm'
KEYWORDS = {
    'LINK_COMPONENTS', 'LINK_LIBS', 'DEPENDS', 'ADD_TO_COMPONENT',
    'PARTIAL_SOURCES_INTENDED', 'DISABLE_LLVM_LINK_LLVM_DYLIB',
    'BUILDTREE_ONLY', 'OBJECT', 'STATIC', 'SHARED', 'MODULE', 'COMPONENT_LIB',
    'INSTALL_WITH_TOOLCHAIN', 'EXPORT', 'DESTINATION', 'PLUGIN_TOOL',
    'ENTITLEMENTS', 'BUNDLE_PATH', 'GENERATE_DRIVER', 'SUPPORT_PLUGINS',
    'PRIVATE', 'PUBLIC', 'INTERFACE', 'ADDITIONAL_HEADERS',
    'ADDITIONAL_HEADER_DIRS', 'EXCLUDE_FROM_ALL', 'NO_INSTALL_RPATH', 'SONAME',
    'OUTPUT_NAME', 'ALWAYS_GENERATE', 'NO_EXPORT', 'DISABLE_PCH',
    'CLANG_IMPORT', 'LINK_LIBS_PRIVATE', 'ADDITIONAL_SOURCES',
    'NO_PLUGIN_DEPENDENCIES', 'IGNORE_EXTERNALIZE_DEBUGINFO', 'SDK_VERSION',
    'HAS_JIT', 'LINK_COMPONENTS_PRIVATE'}
LIBCMDS = {'add_llvm_component_library': 'llvm', 'add_llvm_target': 'llvm',
           'add_llvm_library': 'llvm', 'add_clang_library': 'clang',
           'add_lld_library': 'lld', 'add_lldb_library': 'lldb',
           'add_mlir_library': 'mlir', 'add_flang_library': 'flang',
           'add_llvm_tool': 'tool', 'add_clang_tool': 'tool',
           'add_lld_tool': 'tool', 'add_llvm_utility': 'tool',
           'add_tablegen': 'tablegen', 'add_clang_executable': 'tool',
           'add_llvm_executable': 'tool', 'add_lldb_tool': 'tool'}
TG_CMDS = {'tablegen', 'clang_tablegen', 'lldb_tablegen', 'mlir_tablegen',
    'lld_tablegen'}


def strip_comments(text):
    out = []
    for line in text.splitlines():
        res, q = [], False
        i = 0
        while i < len(line):
            c = line[i]
            if c == '"':
                q = not q
            if c == '#' and not q and not line.startswith('#[[', i):
                break
            res.append(c)
            i += 1
        out.append(''.join(res))
    return '\n'.join(out)


def calls(text):
    text = strip_comments(text)
    for m in re.finditer(r'(?m)\b([A-Za-z_][A-Za-z0-9_]*)\s*\(', text):
        name = m.group(1)
        i, depth = m.end(), 1
        while i < len(text) and depth:
            if text[i] == '(':
                depth += 1
            elif text[i] == ')':
                depth -= 1
            i += 1
        body = text[m.end():i - 1]
        args = [a.strip('"') for a in re.findall(r'"[^"]*"|[^\s()]+', body)]
        yield name.lower(), args, text.count('\n', 0, m.start()) + 1


def segment(args):
    seg, key = defaultdict(list), '_'
    for a in args:
        if a in KEYWORDS:
            key = a
            continue
        seg[key].append(a)
    return seg


# Options that are OFF in the ratified configuration: appends guarded by
# if(<option>) are not part of the production closure.
DISABLED = {'CLANG_ENABLE_CIR', 'LLVM_INCLUDE_TESTS', 'CLANG_INCLUDE_TESTS',
            'LLVM_BUILD_TESTS', 'LLVM_INCLUDE_EXAMPLES',
            'CLANG_ENABLE_OBJC_REWRITER',
            'LLVM_TOOL_LLVM_DRIVER_BUILD', 'LLVM_LINK_LLVM_DYLIB',
            'CLANG_LINK_CLANG_DYLIB'}


class Archive:
    def __init__(self, path, sha):
        h = hashlib.sha256()
        with open(path, 'rb') as f:
            for b in iter(lambda: f.read(1 << 20), b''):
                h.update(b)
        if h.hexdigest() != sha:
            sys.exit('archive identity mismatch')
        self.z = zipfile.ZipFile(path)
        names = self.z.namelist()
        self.prefix = names[0].split('/', 1)[0] + '/'

    def read_text(self, rel):
        return self.z.read(self.prefix + rel).decode('utf-8', 'replace')


def main():
    arc = Archive(sys.argv[1], sys.argv[2])
    del sys.argv[1:3]
    inv_path, out_dir = sys.argv[1], Path(sys.argv[2])
    out_dir.mkdir(parents=True, exist_ok=True)
    sizes = {}
    for r in csv.DictReader(open(inv_path)):
        sizes[r['path']] = int(r['size_bytes'])
    nodes, groups, tg_rows = {}, defaultdict(set), []
    extra_links = defaultdict(set)
    cm_files = sorted(p for p in sizes if p.endswith('CMakeLists.txt'))
    for rel in cm_files:
        d = os.path.dirname(rel)
        text = arc.read_text(rel)
        cur_lc = []
        cur_tgdef = ''
        variables, ifs = {}, []
        for name, args, line in calls(text):
            if name == 'if':
                ifs.append(['if', args])
                continue
            if name in ('elseif', 'else') and ifs:
                ifs[-1] = ['else', args]
                continue
            if name == 'endif' and ifs:
                ifs.pop()
                continue
            off = any(k == 'if' and any(a in DISABLED for a in c)
                and 'NOT' not in c
                      for k, c in ifs)
            if name in ('set', 'list') and args:
                if off:
                    continue
                if name == 'set' and args[0] not in ('LLVM_LINK_COMPONENTS',
                                                     'LLVM_TARGET_DEFINITIONS'):
                    variables[args[0]] = args[1:]
                elif name == 'list' and len(args) > 1 and args[0] == 'APPEND':
                    variables.setdefault(args[1], []).extend(args[2:])
            exp = []
            for a in args:
                m = re.fullmatch(r'\$\{([A-Za-z0-9_]+)\}', a)
                if m and m.group(1) in variables:
                    exp += variables[m.group(1)]
                else:
                    exp += [a]
            args = exp
            if name == 'set' and args and args[0] == 'LLVM_LINK_COMPONENTS':
                cur_lc = args[1:]
            elif name == 'set' and len(args) > 1 and \
                    args[0] == 'LLVM_TARGET_DEFINITIONS':
                cur_tgdef = args[1]
            elif name == 'add_llvm_component_group' and args:
                groups.setdefault(args[0], set())
            elif name in LIBCMDS and args:
                kind = LIBCMDS[name]
                seg = segment(args[1:])
                n = args[0]
                if name == 'add_llvm_target':
                    n = 'LLVM' + n
                if name == 'add_tablegen':
                    seg = segment(args[2:])
                    # TableGen.cmake add_tablegen appends the TableGen
                    # component.
                    seg['LINK_COMPONENTS'] = \
                        seg.get('LINK_COMPONENTS', []) + ['TableGen']
                objs = [re.sub(r'^\$<TARGET_OBJECTS:(obj\.)?([^>]+)>$',
                               r'\2', a)
                        for a in args if a.startswith('$<TARGET_OBJECTS:')]
                key = n
                srcs = [a for a in seg['_']
                    if re.search(r'\.(c|cc|cpp|S|s|asm)$', a)]
                lc = seg.get('LINK_COMPONENTS', []) + (cur_lc
                    if kind in ('tool', 'tablegen', 'clang', 'lld', 'lldb',
                    'flang', 'mlir') else [])
                if name in ('add_llvm_component_library', 'add_llvm_target',
                    'add_llvm_library') and not seg.get('LINK_COMPONENTS'):
                    lc = lc + cur_lc
                nodes[key] = {'name': key, 'kind': kind, 'cmd': name, 'dir': d,
                    'line': line,
                              'sources': srcs, 'link_components': lc,
                              'link_libs': seg.get('LINK_LIBS', [])
                              + seg.get('PRIVATE', [])
                              + seg.get('PUBLIC', []) + objs,
                              'depends': seg.get('DEPENDS', []),
                              'add_to_component':
                                  seg.get('ADD_TO_COMPONENT', [])}
                for g in seg.get('ADD_TO_COMPONENT', []):
                    groups[g].add(key)
            elif name in ('clang_target_link_libraries',
                'target_link_libraries', 'lld_target_link_libraries') and args:
                extra_links[args[0]].update(a for a in args[1:]
                    if a not in KEYWORDS)
            elif name in TG_CMDS and len(args) >= 2:
                if name == 'tablegen':
                    # tablegen(<project> <output> <args...>)
                    tg_rows.append([rel, line, name, args[0], args[1],
                                    ' '.join(args[2:]), cur_tgdef])
                else:
                    # clang_tablegen(<output> <args...> SOURCE x TARGET y)
                    src = cur_tgdef
                    if 'SOURCE' in args[:-1]:
                        src = args[args.index('SOURCE') + 1]
                    tg_rows.append([rel, line, name, name.split('_')[0],
                                    args[0], ' '.join(args[1:]), src])
    for k, v in extra_links.items():
        if k in nodes:
            nodes[k]['link_libs'] = sorted(set(nodes[k]['link_libs']) | v)
    # Target groups: LLVM<T>CodeGen belongs to group <T>.
    for k, v in nodes.items():
        if v['cmd'] == 'add_llvm_target':
            groups[k[4:-7] if k.endswith('CodeGen') else k[4:]].add(k)
    json.dump({'nodes': nodes, 'groups': {k: sorted(v) for k,
        v in groups.items()}},
              open(out_dir / 'cmake-nodes.json', 'w'), indent=1, sort_keys=True)
    with open(out_dir / 'cmake-tablegen.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['cmakelists', 'line', 'command', 'project', 'output',
            'arguments', 'td_input'])
        w.writerows(tg_rows)

    node_dirs = {v['dir'] for v in nodes.values()}
    # LLVM component names are case-insensitive (llvm-config lowercases them).
    lower_index = {}
    for k in nodes:
        if k.startswith('LLVM'):
            lower_index.setdefault(k[4:].lower(), k)

    def dir_bytes(d):
        tot = 0
        pre = d + '/'
        for p, s in sizes.items():
            if p.startswith(pre):
                rest = os.path.dirname(p)
                # stop at a nested directory that owns its own node
                owner = rest
                while owner != d and owner not in node_dirs:
                    owner = os.path.dirname(owner)
                if owner == d:
                    tot += s
        return tot

    for spec in sys.argv[3:]:
        label, rest = spec.split('=', 1)
        roots, _, tg = rest.partition('@')
        targets = tg.split(',') if tg else ['X86']
        resolved, missing, edges = set(), set(), set()

        def comp(c, is_lib=False):
            c = c.strip()
            out = []
            if c in ('${LLVM_TARGETS_TO_BUILD}', 'AllTargetsCodeGens',
                     'native', 'nativecodegen', 'Native', 'NativeCodeGen'):
                for t in targets:
                    if c == '${LLVM_TARGETS_TO_BUILD}':
                        out += groups.get(t, [])
                    else:
                        out += ['LLVM%sCodeGen' % t]
                return out
            m = re.match(r'AllTargets(AsmParsers|Descs|Disassemblers|Infos'
                         r'|MCAs|TargetMCAs)$', c)
            if m:
                suf = {'AsmParsers': 'AsmParser', 'Descs': 'Desc',
                    'Disassemblers': 'Disassembler',
                       'Infos': 'Info', 'MCAs': 'TargetMCA',
                       'TargetMCAs': 'TargetMCA'}[m.group(1)]
                return ['LLVM%s%s' % (t, suf) for t in targets]
            if c in groups and c in targets:
                return sorted(groups[c])
            if c.startswith('$') or c.startswith('-'):
                return []
            if not is_lib and 'LLVM' + c in nodes:
                return ['LLVM' + c]
            if c in nodes:
                return [c]
            if 'LLVM' + c in nodes:
                return ['LLVM' + c]
            low = c.lower()
            alias = {'scalar': 'LLVMScalarOpts', 'objcarc': 'LLVMObjCARCOpts'}
            if low in alias:
                return [alias[low]]
            if low in lower_index:
                return [lower_index[low]]
            return ['?' + c]

        stack = list(roots.split(','))
        while stack:
            n = stack.pop()
            if n in resolved:
                continue
            if n not in nodes:
                missing.add(n)
                continue
            resolved.add(n)
            v = nodes[n]
            deps = []
            for c in v['link_components']:
                deps += comp(c)
            for l in v['link_libs']:
                deps += comp(l, True) if not l.startswith('${') else []
            for dep in deps:
                if dep.startswith('?'):
                    missing.add(dep[1:])
                    continue
                edges.add((n, dep))
                stack.append(dep)
        info = {'label': label, 'roots': roots.split(','), 'targets': targets,
                'nodes': sorted(resolved),
                'unresolved_references': sorted(missing),
                'edges': sorted(edges),
                'dirs': sorted({nodes[n]['dir'] for n in resolved}),
                'source_dir_bytes': sum(dir_bytes(d) for d in {nodes[n]['dir']
                for n in resolved})}
        json.dump(info, open(out_dir / ('closure-%s.json' % label),
            'w'), indent=1)
        print(label, len(resolved), 'nodes', len(info['dirs']), 'dirs',
            info['source_dir_bytes'],
              'bytes; unresolved', len(missing))
    print(len(nodes), 'nodes;', len(tg_rows), 'tablegen invocations;',
        len(cm_files), 'CMakeLists')


if __name__ == '__main__':
    main()
