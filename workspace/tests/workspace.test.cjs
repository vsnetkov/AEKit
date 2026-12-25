"use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const M=require("../model.js"),C=require("../content.js"),Z=require("../zip.js");
const entry=(changes={})=>({...M.demo[0],...changes});
test("all approved placement categories and workspace directions",()=>{
  assert.equal(M.categories.length,11);
  for(const [category] of M.categories)assert.equal(M.projectRoot(entry({category})),category+"/TaskBoard");
  for(const x of ["Archive/Completed","Archive/Deprecated","Archive/Intake","Archive/Recovery",
    "_Workspace/migration","_Workspace/registry","_Workspace/scripts","_Workspace/standards","_Workspace/templates"])
    assert(M.workspaceDirs.includes(x));
});
test("layout and profile independent; optional folders only",()=>{
  for(const profile of ["P1","P2","P3","P4"]){
    const c=M.projectPaths(entry({layout:"Classic",profile,extras:[]}));
    assert.equal(c.repo,c.root);assert(!c.dirs.some(x=>x.endsWith("/runtime/")||x.endsWith("/worktrees/")));
    const m=M.projectPaths(entry({layout:"Managed",profile,extras:[]}));
    assert.equal(m.repo,m.root+"/repo");assert.equal(m.dirs.length,5);
    for(const x of M.extraNames)assert(M.projectPaths(entry({profile,extras:[x]})).dirs.includes(m.root+"/"+x+"/"));
  }
});
test("reject malformed names and paths",()=>{
  for(const name of ["","..","../escape","a/b","a\\b","C:foo","CON","nul","COM9","LPT1","<script>","x "," x","x.","Ж","a".repeat(49)])
    assert.throws(()=>M.validateEntry(entry({name})),/name/);
});
test("reject invalid category, profile, layout, lifecycle and extras",()=>{
  for(const patch of [{category:"Archive/Completed"},{category:"../../x"},{profile:"P9"},{profile:["P2"]},
    {layout:"Other"},{lifecycle:"PASS"},{extras:["../escape"]},{extras:["docs","docs"]},
    {layout:"Classic",extras:["runtime"]},{extraField:true}])assert.throws(()=>M.validateEntry(entry(patch)));
});
test("case-insensitive unique registry names and safe object keys",()=>{
  assert.throws(()=>M.addEntry([entry()],entry({name:"taskboard",category:"Web"})),/duplicate/);
  const x=M.placement([entry({name:"constructor"})]);
  assert.equal(x.ProjectPaths.constructor,"Products/constructor");
});
test("catalog round trip and strict schema",()=>{
  const text=M.serializeCatalog(M.demo);
  assert.deepEqual(M.parseCatalog(text),M.validateCatalog(M.demo));
  assert.throws(()=>M.parseCatalog("{"),/json/);
  assert.throws(()=>M.parseCatalog('{"schema":"wrong","projects":[]}'),/schema/);
  assert.throws(()=>M.parseCatalog('{"schema":"AEKit.WorkspacePlan.v1","projects":[],"root":"C:"}'),/schema/);
  assert.throws(()=>M.parseCatalog(" ".repeat(65537)),/limit/);
  assert.throws(()=>M.validateCatalog(Array.from({length:101},(_,i)=>entry({name:"P"+i}))),/limit/);
});
test("workspace archive contains catalog, registry, templates and only planned projects",()=>{
  for(const lang of ["ru","en"]){
    const all=C.workspaceEntries(M.demo,lang),map=Object.fromEntries(all.map(e=>[e.path,e.content]));
    for(const p of ["Projects/README.md","Projects/AGENTS.md","Projects/index.html",
      "Projects/_Workspace/standards/engineering-standard.md","Projects/_Workspace/standards/project-placement.json",
      "Projects/_Workspace/registry/project-catalog.json","Projects/_Workspace/templates/project/AGENTS.md",
      "Projects/Products/TaskBoard/repo/AGENTS.md","Projects/Web/PortfolioSite/README.md","Projects/Internal/Data/LocalDataTools/repo/plan.md"])
      assert(Object.hasOwn(map,p),p);
    assert.deepEqual(M.parseCatalog(map["Projects/_Workspace/registry/project-catalog.json"]),M.validateCatalog(M.demo));
    assert.equal(JSON.parse(map["Projects/_Workspace/standards/project-placement.json"]).ProjectPaths.TaskBoard,"Products/TaskBoard");
    assert(map["Projects/index.html"].includes("NOT RUN"));
    assert(all.every(x=>!x.path.includes("/.git/")&&!x.path.endsWith("/.env")));
    assert.equal(new Set(all.map(x=>x.path)).size,all.length);
    assert(Z.pack(all).length>1000);
  }
});
test("empty workspace does not invent projects",()=>{
  const x=C.workspaceEntries([],"ru");
  assert.equal(JSON.parse(x.find(e=>e.path.endsWith("project-catalog.json")).content).projects.length,0);
  assert(!x.some(e=>e.path.includes("TaskBoard/repo")));
});
test("prompt is a plan, project archive includes exact docs, no authorization",()=>{
  for(const lang of ["ru","en"]){
    const e=entry({category:"Clients",name:"Sample",extras:["assets"]});
    const p=C.prompt(e,lang),x=C.projectEntries(e,lang);
    assert(p.includes("Projects/Clients/Sample/"));assert(p.includes("Strategy → Task → Diff"));
    assert(x.some(q=>q.path==="Projects/Clients/Sample/repo/AGENTS.md"));
    assert(x.some(q=>q.path==="Projects/Clients/Sample/assets/"));
    assert(!x.some(q=>q.path.endsWith("/runtime/")));
  }
});
test("ZIP integrity primitive and unsafe paths",()=>{
  assert.equal(Z.crc32(new TextEncoder().encode("123456789")),0xcbf43926);
  for(const p of ["../x","/x","x\\y","C:x","a/../b","x//y","CON","x/COM1.txt","x."])
    assert.throws(()=>Z.pack([{path:p,content:"x"}]));
  assert.throws(()=>Z.pack([{path:"x",content:"x"},{path:"X",content:"y"}]),/duplicate/);
  assert.throws(()=>Z.pack([{path:"x",content:"x"},{path:"x/y",content:"y"}]),/parent/);
  assert.throws(()=>Z.pack([{path:"x/",content:"x"}]),/duplicate/);
});
test("largest supported catalog remains bounded",()=>{
  const entries=Array.from({length:100},(_,i)=>entry({name:"Project"+i,extras:[...M.extraNames]}));
  const b=Z.pack(C.workspaceEntries(entries,"ru"));assert(b.length<8*1024*1024);
});
