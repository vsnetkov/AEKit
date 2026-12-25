/* UI: all user input rendered as text, validated before export. */
(function(){
  "use strict";
  const M=AEKitModel,C=AEKitContent,Z=AEKitZip,$=id=>document.getElementById(id);
  const en={
    navBuilder:"Builder",navStructure:"Structure",navCatalog:"Catalog",hero:"From idea to organized project.",
    lead:"One workspace for products, client work and internal tools. Choose purpose, layout and risk; get a plan, agent instructions and a starter archive.",
    localOnly:"Runs locally. No disk scanning, Git setup or data transfer. Paths are relative; all technical checks are NOT RUN.",
    build:"01 / New project",name:"Folder name",nameHint:"Latin letters, digits, hyphens and underscores; up to 48 characters.",
    category:"Project purpose",layout:"Layout",profile:"Engineering profile",lifecycle:"Declared lifecycle",
    optional:"Optional Managed folders",optionalHint:"Create only needed folders. Choose layout, profile and stack independently.",
    add:"Add to catalog",projectZip:"Download project ZIP",path:"Proposed path",next:"Next step",
    nextText:"Give your agent this plan. Agree scope and tests before writing files.",copy:"Copy prompt",showPrompt:"View prompt",
    structureTitle:"02 / Workspace",structureIntro:"Classify by purpose, not by technology. Keep components of one product together.",
    placements:"Where projects belong",classicTitle:"Classic and Managed",classicText:"Classic: the project directory is the repository. Managed: source lives in repo/ and external materials and working copies are separated as needed.",
    archivesTitle:"Archive and coordination",archivesText:"Archive holds completed, deprecated, intake and recovery materials. _Workspace holds standards, templates, migration, registry and shared scripts. Lifecycle changes do not move projects.",
    catalogTitle:"03 / Project catalog",catalogIntro:"Plan placement. Export produces folders, documents, an HTML catalog and JSON registry. Entries do not prove files exist.",
    demo:"Load 3 examples",import:"Import plan JSON",json:"Export JSON",clear:"Clear list",project:"Project",
    catalogPath:"Project path",profileShort:"Profile",lifecycleShort:"Lifecycle",verification:"Verification",action:"Action",
    empty:"The catalog is empty. Add a project from the builder or load synthetic examples.",
    exportTitle:"Get your workspace structure",exportText:"The archive includes Projects, listed project scaffolds, common AGENTS.md and standard, templates, registry and standalone index.html. Extract to a new empty directory, then approve actual placement.",
    workspaceZip:"Download workspace ZIP",workflowTitle:"04 / From structure to development",
    strategy:"Goal, architecture, Build vs Adopt",task:"Scope, criteria, tests, recovery",diff:"Changes and actual verification",
    review:"Independent risk-based review",release:"Separate owner decision",workflowNote:"P1–P4 do not grant permissions. Coordinate branches and file ownership. Do not create worktrees automatically: they are not sandboxes.",
    footer:"Local plan builder. Not an access-control system."
  };
  const ru={};
  document.querySelectorAll("[data-t]").forEach(el=>{ru[el.dataset.t]=el.textContent;});
  let lang="ru", entries=[], editing=null, current=null;
  const isRU=()=>lang==="ru";
  const text=(r,e)=>isRU()?r:e;
  const extraInputs=[...$("extras").querySelectorAll('input[type="checkbox"]')];
  function message(el,value,error=false){
    el.textContent=value;el.classList.toggle("error",error);
  }
  function errorMessage(err){
    const key=err&&err.message;
    const table={
      name:["Некорректное имя каталога. Используйте допустимое ASCII-имя, не системное имя Windows.","Invalid folder name. Use an allowed ASCII name, not a reserved Windows name."],
      duplicate:["Такое имя уже есть в каталоге (без учёта регистра).","That name already exists (case-insensitive)."],
      limit:["Превышен лимит: до 100 проектов, JSON до 64 КиБ.","Limit exceeded: 100 projects, JSON up to 64 KiB."],
      schema:["Это не план AEKit.WorkspacePlan.v1. Внутренние реестры не импортируются автоматически.","Not an AEKit.WorkspacePlan.v1 plan. Private registries are not imported automatically."],
      json:["Не удалось разобрать JSON.","Could not parse JSON."]
    };
    return text(...(table[key]||["Некорректный план или невозможен экспорт. Проверьте поля и формат.","Invalid plan or export failed. Check fields and format."]));
  }
  function option(value,label){const o=document.createElement("option");o.value=value;o.textContent=label;return o;}
  function populate(){
    const category=$("category").value||"Products", life=$("lifecycle").value||"PROPOSED";
    $("category").replaceChildren(...M.categories.map(c=>option(c[0],c[0]+" — "+c[isRU()?1:2])));
    $("category").value=category;
    $("lifecycle").replaceChildren(...M.lifecycle.map(x=>option(x,x)));$("lifecycle").value=life;
    const dl=$("categoryList");dl.replaceChildren();
    for(const c of M.categories){const dt=document.createElement("dt"),dd=document.createElement("dd");dt.textContent=c[0]+"/";dd.textContent=c[isRU()?1:2];dl.append(dt,dd);}
    $("workspaceTree").textContent=M.workspaceTree();
  }
  function raw(){
    return {name:$("name").value,category:$("category").value,layout:$("layout").value,
      profile:$("profile").value,lifecycle:$("lifecycle").value,
      extras:$("layout").value==="Managed"?extraInputs.filter(x=>x.checked).map(x=>x.value):[]};
  }
  function renderProject(){
    $("extras").disabled=$("layout").value==="Classic";
    $("profileHint").textContent=M.profiles[$("profile").value][isRU()?0:1];
    $("add").textContent=editing===null?(isRU()?ru.add:en.add):text("Сохранить запись","Save entry");
    $("cancelEdit").hidden=editing===null;
    $("profileTag").textContent=$("profile").value+" / "+$("layout").value;
    try{
      current=M.validateEntry(raw());
      $("name").removeAttribute("aria-invalid");
      $("pathText").textContent="Projects/"+M.projectRoot(current)+"/";
      $("tree").textContent=M.projectTree(current);
      $("prompt").value=C.prompt(current,lang);
      message($("formMessage"),"");
    }catch(err){
      current=null;$("name").setAttribute("aria-invalid","true");
      $("pathText").textContent=text("Уточните имя","Check the name");$("tree").textContent="";$("prompt").value="";
      message($("formMessage"),errorMessage(err),true);
    }
    ["add","projectZip","copy"].forEach(id=>{$(id).disabled=!current;});
    $("copyMessage").textContent="";
  }
  function loadEntry(e){
    editing=e.name;$("name").value=e.name;$("category").value=e.category;$("layout").value=e.layout;
    $("profile").value=e.profile;$("lifecycle").value=e.lifecycle;
    extraInputs.forEach(x=>{x.checked=e.extras.includes(x.value);});
    renderProject();$("name").focus();
  }
  function renderCatalog(){
    const body=$("rows");body.replaceChildren();
    for(const e of entries){
      const tr=document.createElement("tr");
      for(const value of [e.name,M.projectRoot(e),e.layout,e.profile,e.lifecycle,"NOT RUN"]){
        const td=document.createElement("td");td.textContent=value;tr.append(td);
      }
      const td=document.createElement("td"),edit=document.createElement("button"),remove=document.createElement("button");
      edit.type=remove.type="button";edit.textContent=text("Изменить","Edit");remove.textContent=text("Убрать","Remove");
      edit.setAttribute("aria-label",edit.textContent+" "+e.name);remove.setAttribute("aria-label",remove.textContent+" "+e.name);
      edit.addEventListener("click",()=>loadEntry(e));
      remove.addEventListener("click",()=>{
        entries=entries.filter(x=>x.name!==e.name);
        if(editing===e.name){editing=null;renderProject();}
        renderCatalog();message($("catalogMessage"),text("Запись удалена из плана, файлы не затронуты.","Removed from plan; no files affected."));
      });
      td.append(edit,document.createTextNode(" "),remove);tr.append(td);body.append(tr);
    }
    $("count").textContent=String(entries.length);
    $("empty").hidden=entries.length>0;
    $("demo").disabled=entries.length>0;
    $("import").disabled=entries.length>0;
    $("clear").disabled=entries.length===0;
  }
  function setLanguage(){
    document.documentElement.lang=lang;
    document.querySelectorAll("[data-t]").forEach(el=>{el.textContent=(isRU()?ru:en)[el.dataset.t];});
    $("language").textContent=isRU()?"EN":"RU";
    $("language").setAttribute("aria-label",text("Switch to English","Переключить на русский"));
    $("cancelEdit").textContent=text("Отмена","Cancel");
    populate();renderProject();renderCatalog();message($("catalogMessage"),"");
  }
  function download(name,data,type){
    const url=URL.createObjectURL(new Blob([data],{type})),a=document.createElement("a");
    a.href=url;a.download=name;document.body.append(a);
    a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),2000);
  }
  const cancel=document.createElement("button");cancel.id="cancelEdit";cancel.type="button";cancel.hidden=true;
  $("add").after(cancel);cancel.addEventListener("click",()=>{editing=null;renderProject();});
  for(const id of ["name","category","layout","profile","lifecycle","extras"]){
    $(id).addEventListener(id==="name"?"input":"change",renderProject);
  }
  $("language").addEventListener("click",()=>{lang=isRU()?"en":"ru";setLanguage();});
  $("add").addEventListener("click",()=>{
    if(!current)return;
    try{
      entries=M.addEntry(entries.filter(e=>e.name!==editing),current);
      editing=null;renderProject();renderCatalog();
      message($("formMessage"),text("Запись сохранена в плане. Файлы не создавались.","Saved in plan. No files created."));
    }catch(e){message($("formMessage"),errorMessage(e),true);}
  });
  $("projectZip").addEventListener("click",()=>{
    if(!current)return;
    try{download(current.name+".zip",Z.pack(C.projectEntries(current,lang)),"application/zip");message($("formMessage"),text("Архив подготовлен. Распакуйте в новый пустой каталог.","Archive prepared. Extract to a new empty directory."));}
    catch(e){message($("formMessage"),errorMessage(e),true);}
  });
  $("workspaceZip").addEventListener("click",()=>{
    try{download("AEKit-workspace.zip",Z.pack(C.workspaceEntries(entries,lang)),"application/zip");message($("catalogMessage"),text("Архив плана подготовлен: ","Plan archive prepared: ")+entries.length+text(" проектов."," projects."));}
    catch(e){message($("catalogMessage"),errorMessage(e),true);}
  });
  $("copy").addEventListener("click",async()=>{
    if(!current)return;
    try{await navigator.clipboard.writeText($("prompt").value);$("copyMessage").textContent=text("Промпт скопирован.","Prompt copied.");}
    catch{const area=$("prompt");area.closest("details").open=true;area.focus();area.select();$("copyMessage").textContent=text("Текст выделен. Скопируйте его вручную.","Text selected. Copy it manually.");}
  });
  $("demo").addEventListener("click",()=>{
    if(entries.length)return;
    entries=M.validateCatalog(M.demo);renderCatalog();
    message($("catalogMessage"),text("Три синтетических примера добавлены. Это не реальные проекты.","Three synthetic examples added. These are not real projects."));
  });
  $("clear").addEventListener("click",()=>{
    if(!entries.length||!window.confirm(text("Очистить только этот план? Файлы не будут удалены.","Clear only this plan? No files will be deleted.")))return;
    entries=[];editing=null;renderProject();renderCatalog();message($("catalogMessage"),"");
  });
  $("json").addEventListener("click",()=>{
    try{download("project-catalog.json",M.serializeCatalog(entries),"application/json");message($("catalogMessage"),text("JSON подготовлен.","JSON prepared."));}
    catch(e){message($("catalogMessage"),errorMessage(e),true);}
  });
  $("import").addEventListener("click",()=>{if(!entries.length)$("file").click();});
  $("file").addEventListener("change",async()=>{
    const file=$("file").files[0];$("file").value="";
    if(!file||entries.length)return;
    try{
      if(file.size>M.MAX_JSON)throw Error("limit");
      const imported=M.parseCatalog(await file.text());
      if(entries.length)throw Error("entry");
      entries=imported;editing=null;renderProject();renderCatalog();message($("catalogMessage"),text("Импортировано записей: ","Imported entries: ")+entries.length);
    }catch(e){message($("catalogMessage"),errorMessage(e),true);}
  });
  setLanguage();
})();
