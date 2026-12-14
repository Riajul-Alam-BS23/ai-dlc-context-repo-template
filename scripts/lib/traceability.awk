# Follow the IDs across the documents: FR requirements, tickets, QA scenarios, api registry IDs, ADRs and PDRs.
# POSIX awk only (BSD awk, gawk and mawk), so no {n} repetition in patterns.
#
# Input:  the files to scan, paths relative to the repository root.
# Output: LEVEL|file|line|message lines, INFO|... lines, and REG|id lines with -v update=1.
# Flags:  -v hasreg=1  when docs/id-registry.txt exists
#         -v update=1  list the IDs missing from the registry instead of warning about them

function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
function clean(t) { sub(/^[:-]+/, "", t); sub(/[:-]+$/, "", t); return t }

function kind(t) {
  if (t ~ /^FR-[A-Z0-9][A-Z0-9]*-[0-9][0-9][0-9]$/) return "FR"
  if (t ~ /^[A-Z][A-Z0-9]*-QA-[0-9][0-9][0-9]$/) return "QA"
  if (t ~ /^ADR-[0-9][0-9][0-9]$/) return "ADR"
  if (t ~ /^PDR-[0-9][0-9][0-9]$/) return "PDR"
  if (t ~ /^api:[a-z0-9][a-z0-9-]*:[a-z0-9][a-z0-9-]*$/) return "API"
  if (t ~ /^(FR|QA|ADR|PDR)-/) return ""
  if (t ~ /^[A-Z][A-Z0-9]*-[0-9][0-9][0-9]$/) return "TICKET"
  return ""
}

function roleOf(f) {
  if (f ~ /id-registry\.txt$/) return "registry"
  if (f ~ /SPECIFICATION\.md$/) return "spec"
  if (f ~ /BACKEND-INDEX\.md$/) return "backend"
  if (f ~ /decisions\/README\.md$/) return "decindex"
  if (f ~ /05-breakdown\/modules\//) return "module"
  if (f ~ /06-development\//) return "test"
  return "other"
}

function firstToken(s,   n, a, i, t) {
  gsub(/[^A-Za-z0-9:_-]+/, " ", s)
  n = split(s, a, " ")
  for (i = 1; i <= n; i++) {
    t = clean(a[i])
    if (t != "") return t
  }
  return ""
}

function emit(level, file, ln, msg) { print level "|" file "|" ln "|" msg }

function known(type, id,   key) {
  key = type SUBSEP id
  return (key in defloc) || (key in idxdef)
}

# A definition: a heading or the first table cell that names the ID.
function define(type, id, file, ln,   key) {
  key = type SUBSEP id
  if (key in defloc) {
    emit("ERROR", file, ln, id " is defined twice (first at " defloc[key] ")")
    return
  }
  defloc[key] = file ":" ln
}

# A row of the decisions index. Not a duplicate of the ADR or PDR file of the same ID.
function defineIndexRow(type, id, file, ln,   key) {
  key = type SUBSEP id
  if (key in idxdef) {
    emit("ERROR", file, ln, id " is listed twice in the decisions index (first at " idxdef[key] ")")
    return
  }
  idxdef[key] = file ":" ln
}

FNR == 1 {
  file = FILENAME
  role = roleOf(file)
  cur = ""
  base = file
  sub(/^.*\//, "", base)
  if (file !~ /TEMPLATE/ && base ~ /^ADR-[0-9][0-9][0-9]/) define("ADR", substr(base, 1, 7), file, 1)
  if (file !~ /TEMPLATE/ && base ~ /^PDR-[0-9][0-9][0-9]/) define("PDR", substr(base, 1, 7), file, 1)
}

role == "registry" {
  l = trim($0)
  if (l == "" || l ~ /^#/) next
  regs[l] = FNR
  regfile = file
  next
}

{
  line = $0
  defkind = ""
  defid = ""
  isheading = (line ~ /^#+[ \t]/)
  istable = (line ~ /^[ \t]*\|/)

  if (isheading || istable) {
    frag = line
    if (isheading) {
      sub(/^#+[ \t]+/, "", frag)
    } else {
      sub(/^[ \t]*\|/, "", frag)
      i = index(frag, "|")
      if (i > 0) frag = substr(frag, 1, i - 1)
    }
    ft = firstToken(frag)
    k = kind(ft)

    if (role == "spec" && isheading) {
      if (k == "FR") { define("FR", ft, file, FNR); cur = ft; defkind = "FR"; defid = ft }
      else if (ft ~ /^FR-/) emit("ERROR", file, FNR, ft " is not a valid requirement ID. Use FR-MODULE-NNN with three digits")
    } else if (role == "module" && (k == "TICKET" || k == "QA")) {
      define(k, ft, file, FNR); defkind = k; defid = ft
      if (k == "TICKET") mtick[file]++
    } else if (role == "test" && k == "QA") {
      define("QA", ft, file, FNR); defkind = "QA"; defid = ft
    } else if (role == "backend" && istable && ft ~ /^api:/) {
      if (k == "API") {
        define("API", ft, file, FNR); defkind = "API"; defid = ft
        nc = split(line, cells, "|")
        for (c = 1; c <= nc; c++) {
          cell = trim(cells[c])
          if (cell == "verified" || cell == "pending" || cell == "not_deployed" || cell == "deprecated") status[ft] = cell
        }
      } else {
        emit("ERROR", file, FNR, ft " is not a valid api ID. Use api:area:feature in lowercase")
      }
    } else if (role == "decindex" && istable && (k == "ADR" || k == "PDR")) {
      defineIndexRow(k, ft, file, FNR); defkind = k; defid = ft
    }
  }

  if (role == "spec" && cur != "" && line ~ /^[ \t]*[-*][ \t]*Priority:/ && line ~ /Must/) prio[cur] = "Must"

  # The backend index describes IDs; it does not use them.
  if (role == "backend") next

  l2 = line
  gsub(/[^A-Za-z0-9:_-]+/, " ", l2)
  n = split(l2, a, " ")
  hasqa = 0
  nfr = 0
  skipped = 0
  for (i = 1; i <= n; i++) {
    t = clean(a[i])
    k = kind(t)
    if (k == "") continue
    if (k == "QA") hasqa = 1
    if (defid != "" && t == defid && !skipped) { skipped = 1; continue }
    if (k == "TICKET" && role != "module" && role != "test") continue
    nref++
    rk[nref] = k; rid[nref] = t; rfile[nref] = file; rln[nref] = FNR; rrole[nref] = role
    if (k == "FR") {
      nfr++; frs[nfr] = t
      if (role == "module") { fcov[t] = 1; modfr[file] = 1 }
    }
  }
  if (hasqa && (role == "module" || role == "test")) {
    for (j = 1; j <= nfr; j++) qacov[frs[j]] = 1
  }
}

END {
  nFR = 0; nT = 0; nQA = 0; nAPI = 0; nADR = 0; nPDR = 0
  for (key in defloc) {
    split(key, p, SUBSEP)
    if (p[1] == "FR") nFR++
    else if (p[1] == "TICKET") nT++
    else if (p[1] == "QA") nQA++
    else if (p[1] == "API") nAPI++
    else if (p[1] == "ADR") nADR++
    else if (p[1] == "PDR") nPDR++
  }
  for (key in idxdef) {
    if (key in defloc) continue
    split(key, p, SUBSEP)
    if (p[1] == "ADR") nADR++
    else if (p[1] == "PDR") nPDR++
  }

  if (nFR == 0) {
    print "INFO|SKIP|No requirements (FR-*) are defined yet, so there is nothing to trace."
    exit
  }
  print "INFO|COUNTS|" nFR " requirements, " nT " tickets, " nQA " QA scenarios, " nAPI " api IDs, " nADR " ADRs, " nPDR " PDRs"

  # References to IDs nobody defines.
  for (i = 1; i <= nref; i++) {
    if (known(rk[i], rid[i])) continue
    dk = rfile[i] SUBSEP rid[i]
    if (dk in reported) continue
    reported[dk] = 1
    if (rk[i] == "FR") where = "in SPECIFICATION.md"
    else if (rk[i] == "API") where = "in BACKEND-INDEX.md"
    else if (rk[i] == "ADR" || rk[i] == "PDR") where = "(no file and no row in the decisions index)"
    else where = "in a module or test document"
    emit("ERROR", rfile[i], rln[i], rid[i] " is referenced but not defined " where)
  }

  # Requirements without work or without a test.
  for (key in defloc) {
    split(key, p, SUBSEP)
    if (p[1] != "FR") continue
    id = p[2]
    split(defloc[key], q, ":")
    if (!(id in fcov)) emit("WARN", q[1], q[2], id " is not referenced by any module document")
    if (prio[id] == "Must" && !(id in qacov)) emit("WARN", q[1], q[2], id " is a must-have with no QA scenario")
  }

  for (f in mtick) {
    if (!(f in modfr)) emit("WARN", f, 0, "defines tickets but cites no FR requirement")
  }

  # Modules that lean on an API that is not ready.
  for (i = 1; i <= nref; i++) {
    if (rk[i] != "API" || rrole[i] != "module") continue
    st = status[rid[i]]
    if (st != "pending" && st != "not_deployed" && st != "deprecated") continue
    dk = "api" SUBSEP rfile[i] SUBSEP rid[i]
    if (dk in reported) continue
    reported[dk] = 1
    emit("WARN", rfile[i], rln[i], "uses " rid[i] " whose status is " st " (see docs/process/AGENT-RULES-BACKEND-API.md)")
  }

  # Published IDs must not disappear.
  for (r in regs) {
    k = kind(r)
    if (k == "") {
      emit("WARN", regfile, regs[r], r " in the registry is not a recognised ID")
      continue
    }
    if (!known(k, r)) {
      emit("ERROR", regfile, regs[r], "published ID " r " is gone from the documents. IDs are never renamed or removed: restore it, or mark it deprecated")
    }
  }

  # IDs that look published but are not in the registry yet.
  nmiss = 0
  for (key in defloc) {
    split(key, p, SUBSEP)
    if ((p[1] == "FR" || p[1] == "API" || p[1] == "ADR" || p[1] == "PDR") && !(p[2] in regs)) {
      nmiss++; missing[p[2]] = 1
    }
  }
  for (key in idxdef) {
    if (key in defloc) continue
    split(key, p, SUBSEP)
    if ((p[1] == "ADR" || p[1] == "PDR") && !(p[2] in regs)) {
      nmiss++; missing[p[2]] = 1
    }
  }
  if (update) {
    for (id in missing) print "REG|" id
  } else if (hasreg && nmiss > 0) {
    for (id in missing) { sample = id; break }
    emit("WARN", "docs/id-registry.txt", 0, nmiss " ID(s) are not in the registry yet (for example " sample "). Once they are published, run ./scripts/check-traceability.sh --update-registry")
  }
}
