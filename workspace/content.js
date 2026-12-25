/* Portable starter documents and safe catalog export. */
(function(root,factory){
  const api=factory(typeof module==="object"&&module.exports?require("./model.js"):root.AEKitModel);
  if(typeof module==="object"&&module.exports)module.exports=api;else root.AEKitContent=api;
})(globalThis,function(M){
  "use strict";
  const ru=lang=>lang==="ru";
  const ignore="# Review before staging; adapt to the actual stack.\n.env\n.env.*\n!.env.example\nnode_modules/\n.venv/\n__pycache__/\n.pytest_cache/\n/dist/\n/build/\n/runtime/\n/tmp/\n";
  const standard={
    ru:"# Инженерный стандарт AEKit — краткая переносимая редакция\n\n"+
    "Основа: организация проектов по назначению, независимый выбор layout, профиля и технологии. "+
    "Один канонический корень на проект. Существующую архитектуру, Git и локальные строгие правила сохранять. "+
    "План и профиль не являются разрешением, проверкой файловой системы или сертификатом.\n\n"+
    "## Профили\n\n- P1: ограниченный эксперимент; цель, синтетические данные, базовая проверка, способ удаления/возврата.\n"+
    "- P2: поддерживаемое приложение; ключевые автотесты, воспроизводимые зависимости, запуск и базовая безопасность.\n"+
    "- P3: эксплуатация; применимые CI/Release Gate, ADR, наблюдаемость, проверка восстановления, миграция, откат, оценка угроз.\n"+
    "- P4: повышенная критичность; дополнительно независимая проверка, трассируемость, происхождение, негативные тесты полномочий и отказов, контроль целостности.\n\n"+
    "## Создание и Git\n\nВыбрать назначение и путь, зарегистрировать их до работ. Рассмотреть BUILD / ADOPT / INTEGRATE / DEFER с проверкой лицензий, происхождения, безопасности и стоимости сопровождения. "+
    "Classic: один каталог репозитория. Managed: repo/ и только нужные внешние worktrees/, assets/, docs/, runtime/. "+
    "Не дублировать каноническую документацию. main или master согласно проекту; feature/, fix/, security/, experiment/, release/, docs/ по необходимости. Не навязывать develop. "+
    "Перед изменением проверить канонический путь, reparse points, Git status, ветку, HEAD и worktrees; если коммита ещё нет, использовать манифест хэшей. Worktree не sandbox.\n\n"+
    "## Работа с агентом\n\nStrategy → Task → Diff. QUICK: малое изменение; STANDARD: ограниченная задача; PHASED: сложное или рискованное изменение. "+
    "Согласовать цель, пути, запреты, критерии, проверки и восстановление. Разделить реализацию, read-only проверку и решение владельца. "+
    "Явно передать общие и локальные AGENTS.md и стандарт. Не предоставлять агенту соседние проекты автоматически. "+
    "Не разрешать commit, push, merge, PR, deploy, reset, clean, rebase или перенос worktrees только по факту разрешения разработки.\n\n"+
    "## Архитектура и безопасность\n\nРазделять ответственности, UI, бизнес-правила, данные, интеграции и тесты. 400 строк — ориентир, 401–500 допустимо при связности, выше 500 — оценить архитектуру, выше 600 — обоснованное разделение или исключение. "+
    "README, AGENTS, plan, CHANGELOG и значимые ADR поддерживать по фактическим изменениям. "+
    "Проверять происхождение и зависимости, не запускать неизвестные скрипты, не передавать секреты или реальные данные без полномочий. "+
    "Проверять допустимые эффекты, изоляцию и негативные сценарии по риску. До мутации определить восстановление; локальная копия на том же диске не независимый резерв. "+
    "Git не заменяет резервирование БД, секретов и незакоммиченных данных. Не повторять мутацию при неизвестном результате.\n\n"+
    "## Приёмка и lifecycle\n\nPROPOSED, RESEARCH, ACTIVE, MAINTENANCE, FROZEN, COMPLETED, DEPRECATED — отдельное решение владельца. "+
    "Lifecycle не подтверждает размещение, тесты, runtime или deploy. Фиксировать команды, среду, идентичность, покрытие, пропуски и последствия. "+
    "PASS, FAIL, BLOCKED и NOT RUN относятся к конкретной проверке. Независимая приёмка и релиз отдельно, когда применимы. Не выполнять лишние этапы ради отчёта.\n",
    en:"# AEKit engineering standard — portable summary\n\n"+
    "Organize by purpose; choose layout, risk profile and stack independently. One canonical project root. Preserve existing architecture, Git and stronger local rules. "+
    "A plan or profile is not permission, filesystem verification or certification.\n\n"+
    "## Profiles\n\n- P1: bounded prototype; objective, synthetic/approved data, basic check and disposal/recovery plan.\n"+
    "- P2: maintained app; key automated tests, reproducible dependencies, setup and baseline security.\n"+
    "- P3: operation; applicable CI/release gate, ADRs, observability, verified backup/restore, migration, rollback and threat review.\n"+
    "- P4: higher assurance; independent review, traceability, provenance, negative authorization/failure tests and integrity controls.\n\n"+
    "## Project setup and Git\n\nChoose purpose and path, register before work. Consider BUILD / ADOPT / INTEGRATE / DEFER; check license, provenance, security and maintenance cost. "+
    "Classic: one repository directory. Managed: repo/ and only needed external worktrees/, assets/, docs/, runtime/. Do not duplicate canonical documentation. "+
    "Use the actual main or master; feature/, fix/, security/, experiment/, release/, docs/ as needed; no mandatory develop. "+
    "Before changes check canonical paths, reparse points, Git status, branch, HEAD and worktrees. Before the first commit use a file-hash manifest. Worktrees are not sandboxes.\n\n"+
    "## Agent workflow\n\nStrategy → Task → Diff. QUICK: small change; STANDARD: bounded task; PHASED: complex or risky change. "+
    "Agree objective, paths, prohibitions, acceptance, checks and recovery. Separate implementation, read-only review and owner decisions. Explicitly load workspace and local instructions and standard; no automatic access to neighboring projects. "+
    "Development authorization does not imply commit, push, merge, PR, deploy, reset, clean, rebase or worktree moves.\n\n"+
    "## Architecture and safety\n\nSeparate responsibilities, UI, business rules, data, integrations and tests. 400 lines is a target, 401–500 may be cohesive, above 500 review architecture, above 600 split meaningfully or document an exception. "+
    "Keep README, AGENTS, plan, CHANGELOG and significant ADRs current when affected. Check provenance and dependencies; do not blindly run unknown scripts or expose secrets or real data without authority. "+
    "Verify authorized effects, isolation and risk-appropriate negative cases. Determine recovery before mutations. Same-disk copies are not independent backups; Git does not replace database, secret or uncommitted-data backups. Do not replay an uncertain mutation.\n\n"+
    "## Acceptance and lifecycle\n\nPROPOSED, RESEARCH, ACTIVE, MAINTENANCE, FROZEN, COMPLETED, DEPRECATED are owner decisions. Lifecycle does not prove placement, tests, runtime or deployment permission. "+
    "Record commands, environment, exact identity, coverage, omissions and effects. PASS, FAIL, BLOCKED and NOT RUN apply only to specific checks. Independent acceptance and release are separate where applicable. Avoid ceremony without benefit.\n"
  };
  function projectDocs(entry,lang,template=false){
    const e=M.validateEntry(entry), L=ru(lang);
    const title=template?(L?"[Название проекта]":"[Project name]"):e.name;
    const path=template?"[approved relative path]":M.projectRoot(e);
    const profile=template?"[P1–P4]":e.profile;
    const layout=template?"[Classic / Managed]":e.layout;
    const status=template?"[owner-approved lifecycle]":e.lifecycle;
    const purpose=L?"[Назначение, аудитория, результат и нецелевые задачи.]":"[Purpose, audience, outcome and non-goals.]";
    const readme="# "+title+"\n\n"+purpose+"\n\n"+(L?"## Паспорт":"## Passport")+
      "\n\n- Path: "+path+"\n- Layout: "+layout+"\n- Profile: "+profile+"\n- Lifecycle: "+status+
      "\n- Verification: NOT RUN\n\n"+(L?"## Архитектура и запуск\n\n[Компоненты, границы, стек, зависимости, проверенные команды и восстановление.]":"## Architecture and setup\n\n[Components, boundaries, stack, dependencies, verified commands and recovery.]")+
      "\n\n[AGENTS.md](AGENTS.md) · [plan.md](plan.md) · [CHANGELOG.md](CHANGELOG.md)\n";
    const agents="# "+title+" — AGENTS\n\n"+(L?
      "Канонический путь (от корня пространства): "+path+". Профиль "+profile+", layout "+layout+".\n\n"+
      "До изменений явно загрузить корневые AGENTS.md, действующий стандарт и локальные правила. Проверить путь, родительские reparse points, Git и чужие изменения. "+
      "Согласовать Strategy → Task → Diff: цель, конкретные пути, эффекты, запреты, критерии, команды и восстановление. "+
      "Разрешённые пути и проверенные команды: [заполнить после инвентаризации]. Пока только планирование. "+
      "Не запускать неизвестные скрипты, не читать секреты, не обращаться к соседним проектам или production без разрешения. "+
      "Commit, push, merge, PR, deploy и разрушительные Git-операции отдельно. "+
      "Отчитаться о фактическом diff, тестах, пропусках и остаточных рисках. Worktree не sandbox.\n":
      "Canonical path (relative to workspace): "+path+". Profile "+profile+", layout "+layout+".\n\n"+
      "Before edits explicitly load workspace AGENTS.md, the standard and local rules. Check path, ancestor reparse points, Git and unrelated work. "+
      "Agree Strategy → Task → Diff: objective, exact paths, effects, prohibitions, criteria, commands and recovery. "+
      "Authorized paths and verified commands: [fill after inspection]. Planning only for now. "+
      "Do not run unknown scripts, read secrets or access neighboring projects/production without authorization. "+
      "Commit, push, merge, PR, deploy and destructive Git actions require separate permission. "+
      "Report actual diff, tests, omissions and residual risks. A worktree is not a sandbox.\n");
    return {"README.md":readme,"AGENTS.md":agents,
      "plan.md":L?"# План\n\n- [ ] Согласовать цель, стек и Build vs Adopt.\n- [ ] Проверить фактическое размещение и правила.\n- [ ] Заполнить команды, область задачи и критерии.\n- [ ] Согласовать Git и реализацию отдельно.\n\nСтатус проверки: NOT RUN.\n":
        "# Plan\n\n- [ ] Agree purpose, stack and Build vs Adopt.\n- [ ] Verify actual placement and rules.\n- [ ] Fill commands, scope and acceptance criteria.\n- [ ] Approve Git setup and implementation separately.\n\nVerification: NOT RUN.\n",
      "CHANGELOG.md":L?"# История изменений\n\nСоздан шаблон плана. Не является подтверждением реализации, Git или выпуска. Записывайте только фактические изменения.\n":
        "# Changelog\n\nPlanning scaffold prepared. No implementation, Git setup or release is claimed. Record actual completed changes only.\n",
      ".gitignore":ignore};
  }
  function projectEntries(entry,lang){
    const e=M.validateEntry(entry), p=M.projectPaths(e);
    const entries=p.dirs.map(path=>({path:"Projects/"+path,content:""}));
    for(const [name,content] of Object.entries(projectDocs(e,lang)))entries.push({path:"Projects/"+p.repo+"/"+name,content});
    return entries;
  }
  function esc(s){return String(s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
  function catalogHtml(entries,lang){
    const es=M.validateCatalog(entries),L=ru(lang), labels=L?["Проект","Путь","Layout","Профиль","Lifecycle (заявлен)","Проверка"]:["Project","Path","Layout","Profile","Lifecycle (declared)","Verification"];
    const rows=es.map(e=>"<tr>"+[e.name,M.projectRoot(e),e.layout,e.profile,e.lifecycle,"NOT RUN"].map(s=>"<td>"+esc(s)+"</td>").join("")+"</tr>").join("\n");
    return '<!doctype html>\n<html lang="'+(L?"ru":"en")+'"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">'+
      '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; style-src \'unsafe-inline\'; base-uri \'none\'; form-action \'none\'">'+
      '<title>AEKit — '+(L?"Каталог":"Catalog")+'</title><style>body{font:16px/1.5 system-ui,sans-serif;background:#f6f5f0;color:#19232d;margin:0;padding:clamp(20px,5vw,70px)}h1{font-size:clamp(30px,5vw,54px);line-height:1.05}main{max-width:1200px;margin:auto}.wrap{overflow:auto}table{width:100%;border-collapse:collapse;text-align:left}th,td{padding:14px 12px;border-bottom:1px solid #c9cdd0;vertical-align:top}th{font-size:13px;text-transform:uppercase}td{overflow-wrap:anywhere}pre{white-space:pre-wrap;background:#202b36;color:#fff;padding:22px;border-radius:4px}small{color:#4d5b66}</style>'+
      '<main><small>AEKit / Workspace plan</small><h1>'+(L?"Каталог проектов":"Project catalog")+'</h1><p>'+
      (L?"План размещения, сформированный из введённых данных. Не сканирование диска. Все технические проверки NOT RUN.":"Placement plan generated from entered data, not a filesystem scan. All technical checks are NOT RUN.")+
      '</p><div class="wrap"><table><thead><tr>'+labels.map(x=>"<th>"+esc(x)+"</th>").join("")+
      '</tr></thead><tbody>'+rows+'</tbody></table></div><p>'+(es.length?"":(L?"Пока нет записей.":"No projects yet."))+'</p>'+
      '<h2>'+(L?"Структура пространства":"Workspace layout")+'</h2><pre>'+esc(M.workspaceTree())+'</pre><p>'+
      (L?"Для изменений импортируйте _Workspace/registry/project-catalog.json обратно в AEKit Builder, проверьте реальные пути и согласуйте изменения. Не распаковывайте поверх существующей среды.":"To edit, import _Workspace/registry/project-catalog.json in AEKit Builder, check actual paths and approve changes. Do not extract over an existing workspace.")+
      '</p></main></html>\n';
  }
  function workspaceEntries(entries,lang){
    const es=M.validateCatalog(entries),L=ru(lang),prefix="Projects/";
    const items=[{path:prefix,content:""},...M.workspaceDirs.map(x=>({path:prefix+x+"/",content:""}))];
    function put(path,content){items.push({path:prefix+path,content});}
    put("README.md",L?"# Рабочее пространство AEKit\n\nПлан, не подтверждённая среда. Проекты по назначению, один канонический корень. "+
      "Путь фиксируется до начала работ в [_Workspace/standards/project-placement.json](_Workspace/standards/project-placement.json). "+
      "При расхождении реестра, документа и диска остановить перенос. Компоненты продукта (web, backend, mobile) остаются вместе. "+
      "Archive не создаёт активные проекты. Lifecycle не перемещает каталог автоматически. Распаковывать только в новый пустой каталог, затем проверять и переносить согласованное вручную.\n\n"+
      "[Общие инструкции](AGENTS.md) · [Стандарт](_Workspace/standards/engineering-standard.md) · [Каталог](index.html)\n\n~~~text\n"+M.workspaceTree()+"\n~~~\n":
      "# AEKit workspace\n\nA plan, not a verified environment. Classify by purpose; one canonical root. "+
      "Register paths in [_Workspace/standards/project-placement.json](_Workspace/standards/project-placement.json) before work. Stop relocation on discrepancies between documents, registry and disk. "+
      "Keep product web/backend/mobile components together. Archive is not a destination for new active projects. Lifecycle does not move folders. Extract to a new empty staging directory; verify and transfer approved files manually.\n\n"+
      "[Instructions](AGENTS.md) · [Standard](_Workspace/standards/engineering-standard.md) · [Catalog](index.html)\n\n~~~text\n"+M.workspaceTree()+"\n~~~\n");
    put("AGENTS.md",L?"# Общие инструкции AEKit\n\nЯвно прочитай [README](README.md), [стандарт](_Workspace/standards/engineering-standard.md), реестр и локальные правила конкретного проекта. "+
      "Проверь канонический путь, родительские ссылки, разрешённую область и Git. Не присоединяй соседние проекты автоматически. "+
      "Strategy → Task → Diff; не расширяй права, не читай секреты, не запускай неизвестные скрипты. "+
      "Git-мутации, публикация и production отдельно согласуются. Не активируй FROZEN/DEPRECATED без решения владельца. Отчёт по фактическим проверкам и пропускам.\n":
      "# AEKit workspace instructions\n\nExplicitly load [README](README.md), the [standard](_Workspace/standards/engineering-standard.md), registry and project-local rules. "+
      "Verify canonical paths, ancestor links, authorized scope and Git. Do not automatically attach neighboring projects. "+
      "Strategy → Task → Diff; no privilege expansion, secrets access or unknown scripts. "+
      "Git mutations, publication and production need separate approval. Do not activate FROZEN/DEPRECATED without owner decision. Report actual checks and omissions.\n");
    put("index.html",catalogHtml(es,lang));
    put("_Workspace/standards/engineering-standard.md",L?standard.ru:standard.en);
    put("_Workspace/standards/project-placement.json",JSON.stringify(M.placement(es),null,2)+"\n");
    put("_Workspace/registry/project-catalog.json",M.serializeCatalog(es));
    put("_Workspace/templates/README.md",L?"# Шаблоны\n\nКопировать только нужные файлы project/ и заполнять фактическими сведениями. Не перезаписывать существующее. Если пропускаете документы, исправьте ссылки. Шаблоны не дают полномочий.\n":"# Templates\n\nCopy only needed files from project/ and fill actual facts. Never overwrite existing files. Adapt links if omitting documents. Templates grant no authority.\n");
    put("_Workspace/templates/project/","");
    for(const [name,content] of Object.entries(projectDocs(M.demo[0],lang,true)))put("_Workspace/templates/project/"+name,content);
    for(const e of es)items.push(...projectEntries(e,lang));
    return items;
  }
  function prompt(entry,lang){
    const e=M.validateEntry(entry);
    return (ru(lang)?"Спланируй проект ":"Plan project ")+e.name+" ("+e.profile+", "+e.layout+").\n"+
      M.projectTree(e)+"\n\n"+(ru(lang)?
      "Проверь назначение, канонический корень, реестр, локальные AGENTS.md и стандарт. Это относительный план, не разрешение на запись. "+
      "Не создавай каталоги поверх существующих и не перемещай репозитории. Предложи стек, Build vs Adopt, Strategy → Task → Diff, точные пути, критерии, проверки и восстановление. "+
      "Сначала согласуй план. Не запускай неизвестные команды, не используй секреты, не выполняй Git-мутации или deploy без отдельного разрешения.":
      "Check purpose, canonical root, registry, local AGENTS.md and standard. This relative plan grants no write permission. "+
      "Do not overwrite existing folders or move repositories. Propose stack, Build vs Adopt, Strategy → Task → Diff, exact paths, criteria, checks and recovery. "+
      "Wait for approval. No unknown commands, secrets, Git mutations or deployment without separate authorization.");
  }
  return Object.freeze({projectDocs,projectEntries,workspaceEntries,catalogHtml,prompt});
});
