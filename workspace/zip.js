/* Minimal UTF-8 ZIP writer using the STORE method (no compression). */
(function(root,factory){
  const api=factory();
  if(typeof module==="object"&&module.exports)module.exports=api;else root.AEKitZip=api;
})(globalThis,function(){
  "use strict";
  const encoder=new TextEncoder(), MAX_BYTES=8*1024*1024, MAX_ENTRIES=3000;
  const table=Uint32Array.from({length:256},(_,i)=>{
    let n=i;for(let j=0;j<8;j++)n=(n&1)?(0xedb88320^(n>>>1)):(n>>>1);return n>>>0;
  });
  function crc32(bytes){
    let c=0xffffffff;
    for(const b of bytes)c=table[(c^b)&255]^(c>>>8);
    return (c^0xffffffff)>>>0;
  }
  function validate(entries){
    if(!Array.isArray(entries)||!entries.length||entries.length>MAX_ENTRIES)throw Error("zip-limit");
    const seen=new Map();
    for(const e of entries){
      if(!e||typeof e.path!=="string"||typeof e.content!=="string"||e.path.length>240)throw Error("zip-entry");
      const dir=e.path.endsWith("/"), segments=(dir?e.path.slice(0,-1):e.path).split("/");
      if(segments.some(s=>!s||s==="."||s===".."||!(/^[A-Za-z0-9_.-]+$/).test(s)||/[. ]$/.test(s)||/^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)/i.test(s)))throw Error("zip-path");
      const key=segments.join("/").toLowerCase();
      if(seen.has(key)||(dir&&e.content!==""))throw Error("zip-duplicate");
      seen.set(key,dir);
    }
    for(const [key] of seen){
      const parts=key.split("/");
      while(parts.length>1){parts.pop();if(seen.get(parts.join("/"))===false)throw Error("zip-parent");}
    }
  }
  function pack(entries){
    validate(entries);
    const files=entries.map(e=>({path:e.path,name:encoder.encode(e.path),data:encoder.encode(e.content)}));
    let localLength=0,centralLength=0;
    for(const f of files){
      f.offset=localLength;f.crc=crc32(f.data);
      localLength+=30+f.name.length+f.data.length;centralLength+=46+f.name.length;
    }
    if(localLength+centralLength+22>MAX_BYTES)throw Error("zip-size");
    const bytes=new Uint8Array(localLength+centralLength+22),v=new DataView(bytes.buffer);
    const w16=(p,x)=>v.setUint16(p,x,true),w32=(p,x)=>v.setUint32(p,x,true);
    let offset=0;
    for(const f of files){
      w32(offset,0x04034b50);w16(offset+4,20);w16(offset+6,0x800);
      w16(offset+12,0x21);w32(offset+14,f.crc);w32(offset+18,f.data.length);w32(offset+22,f.data.length);w16(offset+26,f.name.length);
      bytes.set(f.name,offset+30);bytes.set(f.data,offset+30+f.name.length);
      offset+=30+f.name.length+f.data.length;
    }
    const start=offset;
    for(const f of files){
      w32(offset,0x02014b50);w16(offset+4,20);w16(offset+6,20);w16(offset+8,0x800);
      w16(offset+14,0x21);w32(offset+16,f.crc);w32(offset+20,f.data.length);w32(offset+24,f.data.length);
      w16(offset+28,f.name.length);w32(offset+38,f.path.endsWith("/")?0x10:0);
      w32(offset+42,f.offset);bytes.set(f.name,offset+46);offset+=46+f.name.length;
    }
    w32(offset,0x06054b50);w16(offset+8,files.length);w16(offset+10,files.length);
    w32(offset+12,offset-start);w32(offset+16,start);
    return bytes;
  }
  return Object.freeze({pack,crc32});
});
