/* AEKit portable workspace model. No filesystem, network or Git access. */
(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.AEKitModel = api;
})(globalThis, function () {
  "use strict";
  const categories = [
    ["Products", "Собственные продукты", "Own products"],
    ["Clients", "Клиентские проекты", "Client projects"],
    ["Business", "Бизнес-проекты", "Business projects"],
    ["Media", "Медиапроизводство", "Media projects"],
    ["Web", "Самостоятельные сайты", "Standalone websites"],
    ["Internal/AI", "Внутренние AI-инструменты", "Internal AI tools"],
    ["Internal/Data", "Обработка данных", "Internal data tools"],
    ["Internal/Infrastructure", "Инфраструктура", "Infrastructure"],
    ["Internal/Knowledge", "База знаний", "Knowledge"],
    ["Internal/Studio", "Инструменты студии", "Studio tools"],
    ["Internal/Utilities", "Утилиты", "Utilities"]
  ].map(Object.freeze);
  const workspaceDirs = Object.freeze([
    "Products", "Clients", "Business", "Media", "Web", "Internal",
    ...categories.filter(c => c[0].startsWith("Internal/")).map(c => c[0]),
    "Archive", "Archive/Completed", "Archive/Deprecated", "Archive/Intake", "Archive/Recovery",
    "_Workspace", "_Workspace/migration", "_Workspace/registry", "_Workspace/scripts",
    "_Workspace/standards", "_Workspace/templates"
  ]);
  const profiles = Object.freeze({
    P1: ["Ограниченный эксперимент", "Bounded prototype"],
    P2: ["Поддерживаемое приложение", "Maintained application"],
    P3: ["Эксплуатационный сервис", "Operational service"],
    P4: ["Повышенная критичность", "High assurance"]
  });
  const lifecycle = Object.freeze(["PROPOSED", "RESEARCH", "ACTIVE", "MAINTENANCE", "FROZEN", "COMPLETED", "DEPRECATED"]);
  const extraNames = Object.freeze(["worktrees", "assets", "docs", "runtime"]);
  const docs = Object.freeze(["README.md", "AGENTS.md", "plan.md", "CHANGELOG.md", ".gitignore"]);
  const keys = ["name", "category", "layout", "profile", "lifecycle", "extras"];
  const MAX_PROJECTS = 100;
  const MAX_JSON = 65536;
  const catalogSchema = "AEKit.WorkspacePlan.v1";
  function fail(code) { throw new Error(code); }
  function exactKeys(v, expected) {
    return v && typeof v === "object" && !Array.isArray(v)
      && Object.keys(v).sort().join("|") === expected.slice().sort().join("|");
  }
  function validateEntry(e) {
    if (!exactKeys(e, keys)) fail("entry");
    if (typeof e.name !== "string" || !/^[A-Za-z0-9][A-Za-z0-9_-]{0,47}$/.test(e.name)
        || /^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$/i.test(e.name)) fail("name");
    if (!categories.some(c => c[0] === e.category)) fail("category");
    if (!["Classic", "Managed"].includes(e.layout)) fail("layout");
    if (typeof e.profile !== "string" || !Object.hasOwn(profiles, e.profile)) fail("profile");
    if (!lifecycle.includes(e.lifecycle)) fail("lifecycle");
    if (!Array.isArray(e.extras) || e.extras.length > extraNames.length
        || e.extras.some(x => !extraNames.includes(x))
        || new Set(e.extras).size !== e.extras.length
        || (e.layout === "Classic" && e.extras.length)) fail("extras");
    return { name:e.name, category:e.category, layout:e.layout, profile:e.profile,
      lifecycle:e.lifecycle, extras:extraNames.filter(x => e.extras.includes(x)) };
  }
  function validateCatalog(entries) {
    if (!Array.isArray(entries) || entries.length > MAX_PROJECTS) fail("limit");
    const names = new Set();
    return entries.map(item => {
      const e = validateEntry(item), key = e.name.toLowerCase();
      if (names.has(key)) fail("duplicate");
      names.add(key);
      return e;
    });
  }
  function parseCatalog(text) {
    if (typeof text !== "string" || new TextEncoder().encode(text).length > MAX_JSON) fail("limit");
    let obj;
    try { obj = JSON.parse(text); } catch { fail("json"); }
    if (!exactKeys(obj, ["schema", "projects"]) || obj.schema !== catalogSchema) fail("schema");
    return validateCatalog(obj.projects);
  }
  function serializeCatalog(entries) {
    return JSON.stringify({schema:catalogSchema, projects:validateCatalog(entries)}, null, 2) + "\n";
  }
  function addEntry(entries, entry) { return validateCatalog([...validateCatalog(entries), entry]); }
  function projectRoot(entry) {
    const e = validateEntry(entry);
    return e.category + "/" + e.name;
  }
  function projectPaths(entry) {
    const e = validateEntry(entry), root = projectRoot(e), repo = root + (e.layout === "Managed" ? "/repo" : "");
    const dirs = [root + "/", ...e.layout === "Managed" ? [repo + "/"] : [],
      repo + "/src/", repo + "/tests/", repo + "/docs/", ...e.extras.map(x => root + "/" + x + "/")];
    return {root, repo, dirs, files:docs.map(x => repo + "/" + x)};
  }
  function treeText(paths, rootLabel = "Projects/") {
    const root = new Map();
    for (const raw of paths) {
      const directory = raw.endsWith("/");
      const parts = raw.split("/").filter(Boolean);
      let cursor = root;
      parts.forEach((part, i) => {
        const last = i === parts.length - 1;
        if (!cursor.has(part)) cursor.set(part, {dir:!last || directory, kids:new Map()});
        cursor = cursor.get(part).kids;
      });
    }
    const lines = [rootLabel];
    function walk(node, prefix) {
      const children = [...node.entries()];
      children.forEach(([label, item], i) => {
        const last = i === children.length - 1;
        lines.push(prefix + (last ? "└── " : "├── ") + label + (item.dir ? "/" : ""));
        walk(item.kids, prefix + (last ? "    " : "│   "));
      });
    }
    walk(root, "");
    return lines.join("\n");
  }
  function projectTree(e) {
    const p = projectPaths(e);
    return treeText([...p.dirs, ...p.files].map(x => x.slice(p.root.length+1)).filter(Boolean), "Projects/" + p.root + "/");
  }
  function workspaceTree() {
    return treeText(["README.md","AGENTS.md","index.html",...workspaceDirs.map(x => x+"/"),
      "_Workspace/standards/project-placement.json","_Workspace/standards/engineering-standard.md",
      "_Workspace/registry/project-catalog.json","_Workspace/templates/project/"]);
  }
  function placement(entries) {
    return {
      Schema:"AEKit.PortablePlacement.v1", Root:".",
      TopLevelDirectories:["Products","Clients","Business","Media","Web","Internal","Archive","_Workspace"],
      InternalDirections:categories.filter(c=>c[0].startsWith("Internal/")).map(c=>c[0].split("/")[1]),
      ProjectPaths:Object.fromEntries(validateCatalog(entries).map(e=>[e.name,projectRoot(e)])),
      ArchivedProjectPaths:{},
      Note:"Portable proposed paths only; no filesystem verification or permission grant."
    };
  }
  const demo = Object.freeze([
    {name:"TaskBoard",category:"Products",layout:"Managed",profile:"P2",lifecycle:"PROPOSED",extras:["worktrees"]},
    {name:"PortfolioSite",category:"Web",layout:"Classic",profile:"P1",lifecycle:"PROPOSED",extras:[]},
    {name:"LocalDataTools",category:"Internal/Data",layout:"Managed",profile:"P2",lifecycle:"PROPOSED",extras:[]}
  ].map(e=>Object.freeze({...e,extras:Object.freeze(e.extras)})));
  return Object.freeze({categories:Object.freeze(categories),workspaceDirs,profiles,lifecycle,extraNames,docs,
    MAX_PROJECTS,MAX_JSON,validateEntry,validateCatalog,parseCatalog,serializeCatalog,addEntry,
    projectRoot,projectPaths,projectTree,workspaceTree,treeText,placement,demo});
});
