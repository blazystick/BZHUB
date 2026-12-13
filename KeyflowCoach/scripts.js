let STORE="keyflow_3d_v4";
const defaults=()=>({
 xp:0,sessions:[],days:{},aimGames:[],
 keyErrors:{W:0,A:0,S:0,D:0},
 settings:{color:"#38d9ff",sound:true,theme:"valorant",language:"en",aimTargetColor:"#ff405f",profiles:{},
 crosshair:{enabled:true,color:"#ffffff",size:24,thickness:2,dot:3}}
});
let data;
try{
 const old=JSON.parse(localStorage.getItem(STORE)||"{}");
 data={...defaults(),...old,settings:{...defaults().settings,...(old.settings||{})}};
}catch{data=defaults()}
data.keyErrors={...defaults().keyErrors,...(data.keyErrors||{})};
const $=id=>document.getElementById(id);
let lang=data.settings.language||"en";
const translations={
 tr:{
  wrong:"Yanlış tuş!",correct:"Doğru tuş!",pressed:"Yanlış tuşa bastın.",
  next:"Şu anda",focus:"Bir sonraki denemende",
  completed:"Görev tamamlandı!",start:"Başladı! Sıradaki parlak tuşa bas.",
  reset:"Antrenman sıfırlandı.",ready:"Hazırsan başlayalım.",
  home:"⌂ Genel Bakış",training:"⌨ WASD Antrenman",reflex:"⚡ Refleks Testi",
  aim:"🎯 3D Aim Trainer",coach:"🤖 Antrenör",stats:"📊 Performans",settings:"⚙ Ayarlar",
  reflexReady:"Hazır olduğunda testi başlat.",reflexDone:"Test tamamlandı. Sonuçların aşağıda.",
  coachEmpty:"Henüz WASD verisi yok. Antrenman yapmaya başla.",
  correctAdvice:"Güzel! Doğru tuşa bastın. Sıradaki hareketi de kontrollü yap.",
  wrongAdvice:"Yanlış tuşa bastın. Doğru tuşa odaklan."
 },
 en:{
  wrong:"Wrong key!",correct:"Correct key!",pressed:"You pressed the wrong key.",
  next:"You should press",focus:"Focus on",
  completed:"Training completed!",start:"Started! Press the highlighted key.",
  reset:"Training reset.",ready:"Ready when you are.",
  home:"⌂ Dashboard",training:"⌨ WASD Training",reflex:"⚡ Reflex Test",
  aim:"🎯 3D Aim Trainer",coach:"🤖 Coach",stats:"📊 Performance",settings:"⚙ Settings",
  reflexReady:"Start the test when you are ready.",reflexDone:"Test completed. Your results are below.",
  coachEmpty:"No WASD data yet. Start training.",
  correctAdvice:"Nice! Correct key. Keep your next movement controlled.",
  wrongAdvice:"Wrong key. Focus on the expected key."
 }
};
function tr(key){return translations[lang][key]||key}
const save=()=>{localStorage.setItem(STORE,JSON.stringify(data));renderAll();if(activeUsername)fetch("/api/me/data",{method:"PUT",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({data})}).catch(()=>toast("Sunucuya kaydedilemedi; yerel yedek korundu."))};
function toast(s){$("toast").textContent=s;$("toast").style.display="block";clearTimeout(toast.t);toast.t=setTimeout(()=>$("toast").style.display="none",2200)}

const ACCOUNT_STORE="keyflow_local_accounts_v1";
let authMode="login",activeUsername="";
function readAccounts(){try{return JSON.parse(localStorage.getItem(ACCOUNT_STORE)||"{}")}catch{return {}}}
function writeAccounts(a){localStorage.setItem(ACCOUNT_STORE,JSON.stringify(a))}
async function passwordHash(password,salt){const key=await crypto.subtle.importKey("raw",new TextEncoder().encode(password),"PBKDF2",false,["deriveBits"]);const bits=await crypto.subtle.deriveBits({name:"PBKDF2",salt:new TextEncoder().encode(salt),iterations:120000,hash:"SHA-256"},key,256);return [...new Uint8Array(bits)].map(x=>x.toString(16).padStart(2,"0")).join("")}
function toggleAuthMode(){authMode=authMode==="login"?"register":"login";$("authTitle").textContent=authMode==="login"?"Hesabına giriş yap":"Yeni hesap oluştur";$("authSubmit").textContent=authMode==="login"?"Giriş yap":"Kayıt ol";$("authToggle").textContent=authMode==="login"?"Hesap oluştur":"Giriş ekranına dön";$("authPassword").value="";$("authMessage").textContent=""}
async function loadUserData(username){STORE="keyflow_user_"+username.toLowerCase();let old={};try{old=JSON.parse(localStorage.getItem(STORE)||"{}")}catch{}try{const response=await fetch("/api/me",{credentials:"same-origin"});if(!response.ok)throw new Error("Sunucu oturumu doğrulanamadı.");const remote=await response.json();const remoteData=remote.data||{};data={...defaults(),...(Object.keys(remoteData).length?remoteData:old),settings:{...defaults().settings,...((Object.keys(remoteData).length?remoteData:old).settings||{})}};if(!Object.keys(remoteData).length&&Object.keys(old).length)await fetch("/api/me/data",{method:"PUT",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({data})})}catch(err){throw err}data.keyErrors={...defaults().keyErrors,...(data.keyErrors||{})};activeUsername=username;localStorage.setItem(STORE,JSON.stringify(data));$("authGate").style.display="none";loadSettings();renderAll();refreshCoach();refreshAimProfiles();updateAimLabels()}
async function submitAuth(){const username=$("authUsername").value.trim(),password=$("authPassword").value,msg=$("authMessage");if(!/^[a-zA-Z0-9_]{3,20}$/.test(username)){msg.textContent="Kullanıcı adı 3-20 karakter olmalı; harf, sayı ve _ kullan.";return}if(password.length<10){msg.textContent="Şifre en az 10 karakter olmalı.";return}$("authSubmit").disabled=true;msg.textContent="Sunucuya bağlanılıyor...";try{const response=await fetch(authMode==="register"?"/api/register":"/api/login",{method:"POST",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({username,password})});const result=await response.json();if(!response.ok){msg.textContent=result.error||"İşlem başarısız.";return}await loadUserData(result.username||username);$("authPassword").value="";msg.textContent=""}catch(err){msg.textContent="Yerel sunucuya bağlanılamadı. Siteyi localhost:3000 üzerinden aç."}finally{$("authSubmit").disabled=false}}
function syncAdminPasswordMask(){const actual=$("adminPasswordInput"),mask=$("adminPasswordMask");if(mask)mask.value=actual.value?"******":""}
let adminUnlocked=false;
async function unlockAdmin(){const password=$("adminPasswordInput").value;try{const r=await fetch("/api/admin/login",{method:"POST",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({password})});const result=await r.json();if(!r.ok){$("adminLoginMessage").textContent=result.error||"Yönetici girişi reddedildi.";return}adminUnlocked=true;$("adminLock").style.display="none";$("adminContent").style.display="block";$("adminPasswordInput").value="";syncAdminPasswordMask();renderAdminUsers()}catch{$("adminLoginMessage").textContent="Yerel sunucuya bağlanılamadı."}}
async function lockAdmin(){adminUnlocked=false;try{await fetch("/api/admin/logout",{method:"POST",credentials:"same-origin"})}catch{}$("adminLock").style.display="block";$("adminContent").style.display="none";$("adminPasswordInput").value="";syncAdminPasswordMask()}
function banLocalUser(id,duration){const accounts=readAccounts(),a=accounts[id];if(!a)return;if(duration==="permanent"){a.banPermanent=true;a.banUntil=null}else{a.banPermanent=false;a.banUntil=Date.now()+Number(duration)*1000}writeAccounts(accounts);renderAdminUsers();toast("Ban işlemi uygulandı.")}
function unbanLocalUser(id){const accounts=readAccounts();if(!accounts[id])return;accounts[id].banPermanent=false;accounts[id].banUntil=null;writeAccounts(accounts);renderAdminUsers();toast("Ban kaldırıldı.")}
function removeLocalUser(id){
 const accounts=readAccounts(),a=accounts[id];
 if(!a)return;
 if(!confirm('"'+a.username+'" hesabını ve bu tarayıcıdaki verilerini silmek istiyor musun?'))return;
 delete accounts[id];
 writeAccounts(accounts);
 localStorage.removeItem("keyflow_user_"+id);
 if(activeUsername.toLowerCase()===id){
  activeUsername="";
  $("authGate").style.display="grid";
 }
 renderAdminUsers();
 toast("Kullanıcı hesabı silindi.");
}
function renameLocalUser(id){const accounts=readAccounts(),a=accounts[id];if(!a)return;const next=prompt("Yeni kullanıcı adı:",a.username);if(next===null)return;const name=next.trim(),newId=name.toLowerCase();if(!/^[a-zA-Z0-9_]{3,20}$/.test(name)){alert("Kullanıcı adı 3-20 karakter olmalı.");return}if(newId!==id&&accounts[newId]){alert("Bu kullanıcı adı zaten kullanılıyor.");return}if(newId!==id){const oldKey="keyflow_user_"+id,newKey="keyflow_user_"+newId,stored=localStorage.getItem(oldKey);if(stored!==null)localStorage.setItem(newKey,stored);localStorage.removeItem(oldKey);delete accounts[id]}a.username=name;accounts[newId]=a;writeAccounts(accounts);if(activeUsername.toLowerCase()===id){activeUsername=name;STORE="keyflow_user_"+newId}renderAdminUsers();toast("Kullanıcı adı değiştirildi.")}
function linkMultiAccount(id,otherId){
 const accounts=readAccounts();if(!accounts[id]||!accounts[otherId]||id===otherId)return;
 accounts[id].multiAccounts=Array.isArray(accounts[id].multiAccounts)?accounts[id].multiAccounts:[];
 accounts[otherId].multiAccounts=Array.isArray(accounts[otherId].multiAccounts)?accounts[otherId].multiAccounts:[];
 if(!accounts[id].multiAccounts.includes(otherId))accounts[id].multiAccounts.push(otherId);
 if(!accounts[otherId].multiAccounts.includes(id))accounts[otherId].multiAccounts.push(id);
 writeAccounts(accounts);renderAdminUsers();toast("Multi-account bağlantısı eklendi.");
}
function unlinkMultiAccount(id,otherId){
 const accounts=readAccounts();if(!accounts[id]||!accounts[otherId])return;
 accounts[id].multiAccounts=(accounts[id].multiAccounts||[]).filter(x=>x!==otherId);
 accounts[otherId].multiAccounts=(accounts[otherId].multiAccounts||[]).filter(x=>x!==id);
 writeAccounts(accounts);renderAdminUsers();toast("Multi-account bağlantısı kaldırıldı.");
}
async function renderAdminUsers(){
 const root=$("adminUsers"),query=($("adminUserSearch")?.value||"").trim().toLowerCase();
 root.replaceChildren();root.textContent="Kullanıcılar yükleniyor...";
 try{
  const response=await fetch("/api/admin/users",{credentials:"same-origin"});
  if(!response.ok)throw new Error("Yönetici oturumu geçersiz. Tekrar giriş yap.");
  const result=await response.json(),all=result.users||[],list=all.filter(a=>(a.username||"").toLowerCase().includes(query));
  $("adminUserCount").textContent=all.length;root.replaceChildren();
  if(!list.length){root.textContent=query?"Aramayla eşleşen kullanıcı bulunamadı.":"Henüz hesap oluşturulmadı.";return}
  list.forEach(a=>{
   const row=document.createElement("div");row.className="stat adminUser";
   const info=document.createElement("div"),name=document.createElement("b"),meta=document.createElement("div"),stats=document.createElement("div"),status=document.createElement("div"),actions=document.createElement("div");
   name.textContent=a.username;meta.className="small";meta.textContent="Kayıt: "+new Date(a.created_at).toLocaleDateString()+" · Son giriş: "+(a.last_login?new Date(a.last_login).toLocaleString():"Henüz yok");
   stats.className="small";stats.textContent=(a.sessions||0)+" WASD antrenmanı · "+(a.xp||0)+" XP";
   status.className="small";status.textContent=a.ban_permanent?"DURUM: SÜRESİZ BAN":a.ban_until&&Date.now()<a.ban_until?"Ban bitişi: "+new Date(a.ban_until).toLocaleString():"Durum: Aktif";
   info.append(name,meta,stats,status);
   const linked=(a.multi_accounts||[]).map(id=>all.find(x=>x.id===id)).filter(Boolean);
   if(linked.length){const warning=document.createElement("div");warning.style.cssText="color:#ff647c;font-weight:800;font-size:13px;margin-top:8px";warning.textContent="⚠ BU HESABIN MULTI-ACCOUNT HESAPLARI: "+linked.map(x=>x.username).join(", ");info.append(warning)}
   const linkRow=document.createElement("div");linkRow.className="row";linkRow.style.marginTop="8px";
   const pick=document.createElement("select");const empty=document.createElement("option");empty.value="";empty.textContent="Multi-account bağla...";pick.append(empty);
   all.filter(x=>x.id!==a.id&&!linked.some(y=>y.id===x.id)).forEach(x=>{const o=document.createElement("option");o.value=x.id;o.textContent=x.username;pick.append(o)});
   const linkBtn=document.createElement("button");linkBtn.textContent="Hesap bağla";linkBtn.onclick=async()=>{if(!pick.value)return;const rr=await fetch("/api/admin/multi",{method:"PATCH",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({id:a.id,otherId:Number(pick.value),link:true})});if(!rr.ok){toast("Hesap bağlanamadı.");return}renderAdminUsers()};
   linkRow.append(pick,linkBtn);info.append(linkRow);
   if(linked.length){const unlinkRow=document.createElement("div");unlinkRow.className="row";const unlinkPick=document.createElement("select");linked.forEach(x=>{const o=document.createElement("option");o.value=x.id;o.textContent=x.username;unlinkPick.append(o)});const unlinkBtn=document.createElement("button");unlinkBtn.textContent="Bağlantıyı kaldır";unlinkBtn.onclick=async()=>{const rr=await fetch("/api/admin/multi",{method:"PATCH",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({id:a.id,otherId:Number(unlinkPick.value),link:false})});if(!rr.ok){toast("Bağlantı kaldırılamadı.");return}renderAdminUsers()};unlinkRow.append(unlinkPick,unlinkBtn);info.append(unlinkRow)}
   actions.className="row";
   const rename=document.createElement("button");rename.textContent="Adını değiştir";rename.onclick=async()=>{const next=prompt("Yeni kullanıcı adı:",a.username);if(next===null)return;const rr=await fetch("/api/admin/rename",{method:"PATCH",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({id:a.id,username:next.trim()})});const x=await rr.json();if(!rr.ok){toast(x.error||"İsim değiştirilemedi.");return}renderAdminUsers()};
   const select=document.createElement("select");[["86400000","1 gün"],["604800000","7 gün"],["2592000000","30 gün"],["permanent","Süresiz"]].forEach(([v,t])=>{const o=document.createElement("option");o.value=v;o.textContent=t;select.append(o)});
   const ban=document.createElement("button");ban.className="danger";ban.textContent="Banla";ban.onclick=async()=>{const permanent=select.value==="permanent";const rr=await fetch("/api/admin/ban",{method:"POST",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({id:a.id,permanent,durationMs:permanent?0:Number(select.value)})});const x=await rr.json();if(!rr.ok){toast(x.error||"Ban uygulanamadı.");return}renderAdminUsers()};
   const unban=document.createElement("button");unban.textContent="Banı kaldır";unban.onclick=async()=>{const rr=await fetch("/api/admin/unban",{method:"POST",credentials:"same-origin",headers:{"Content-Type":"application/json"},body:JSON.stringify({id:a.id})});if(!rr.ok){toast("Ban kaldırılamadı.");return}renderAdminUsers()};
   const del=document.createElement("button");del.className="danger";del.textContent="Hesabı sil";del.onclick=async()=>{if(!confirm('"'+a.username+'" hesabını ve verilerini kalıcı olarak silmek istiyor musun?'))return;const rr=await fetch("/api/admin/users/"+a.id,{method:"DELETE",credentials:"same-origin"});if(!rr.ok){toast("Hesap silinemedi.");return}renderAdminUsers()};
   actions.append(rename,select,ban,unban,del);row.append(info,actions);root.append(row);
  });
 }catch(err){root.replaceChildren();root.textContent=err.message||"Kullanıcılar yüklenemedi."}
}
function sound(bad=false){
 if(!data.settings.sound)return;
 try{let c=new AudioContext(),o=c.createOscillator(),g=c.createGain();o.connect(g);g.connect(c.destination);o.frequency.value=bad?160:600;g.gain.value=.04;o.start();o.stop(c.currentTime+.07)}catch{}
}
function showPage(id){
 if(id==="admin"){if(adminUnlocked)renderAdminUsers();else{$("adminLock").style.display="block";$("adminContent").style.display="none";$("adminLoginMessage").textContent="";}}
 else if(adminUnlocked)lockAdmin();
 document.querySelectorAll(".page").forEach(x=>x.classList.toggle("active",x.id===id));
 document.querySelectorAll("nav button").forEach(x=>x.classList.toggle("active",x.dataset.page===id));
 if(id==="coach")refreshCoach();
 if(id==="stats")renderStats();
 if(id==="aim"&&renderer)setTimeout(resize3D,50);
}
$("nav").addEventListener("click",e=>{let b=e.target.closest("[data-page]");if(b)showPage(b.dataset.page)});
function level(){return Math.floor(data.xp/250)+1}

/* TEMA */
function setThemeMode(name){
 const themes=["valorant","phantom","matrix","ice"];
 if(!themes.includes(name))return;
 document.body.classList.add("theme-transition");
 themes.forEach(t=>document.body.classList.remove("theme-"+t));
 document.body.classList.add("theme-"+name);
 data.settings.theme=name;
 const colors={valorant:"#ff4655",phantom:"#bd8cff",matrix:"#39ff91",ice:"#70eaff"};
 data.settings.color=colors[name];
 document.documentElement.style.setProperty("--accent",colors[name]);
 document.querySelectorAll("[data-theme-choice]").forEach(b=>b.classList.toggle("selected",b.dataset.themeChoice===name));
 localStorage.setItem(STORE,JSON.stringify(data));
 setTimeout(()=>document.body.classList.remove("theme-transition"),500);
}

/* DİL */
const fullTranslations={
 "Kontrol Merkezi":"Control Center","Antrenmanlarını ve gelişimini takip et.":"Track your training and progress.",
 "Toplam antrenman":"Total sessions","Ortalama doğruluk":"Average accuracy","Toplam XP":"Total XP",
 "Antrenörün":"Your coach","İlk antrenmanını tamamla.":"Complete your first training session.",
 "Son çalışma":"Last session","Henüz kayıt yok.":"No records yet.","Hızlı başlat":"Quick start",
 "Genel Bakış":"Dashboard","WASD Antrenman":"WASD Training","Refleks Testi":"Reflex Test",
 "Antrenör":"Coach","Performans":"Performance","Ayarlar":"Settings","Oturumu kapat":"Log out",
 "Başlat":"Start","Sıfırla":"Reset","Rastgele dizi":"Random sequence","Yükle":"Load","Sil":"Delete",
 "Profili kaydet":"Save profile","Profil seç":"Select profile","Profil adı":"Profile name",
 "Kullanıcı adı":"Username","Şifre":"Password","Giriş yap":"Log in","Hesap oluştur":"Create account",
 "Yönetici Paneli":"Admin Panel","Yönetici doğrulaması":"Admin verification","Yönetici şifresi":"Admin password",
 "Panele gir":"Enter panel","Kullanıcı yönetimi":"User management","Yenile":"Refresh",
 "Ban süresi, kullanıcı adı ve hesap işlemleri.":"Manage bans, usernames and accounts.",
 "Adını değiştir":"Rename","Banla":"Ban","Banı kaldır":"Unban","Hesabı sil":"Delete account",
 "1 gün":"1 day","7 gün":"7 days","30 gün":"30 days","Süresiz":"Permanent",
 "Tüm verileri sıfırla / Reset all data":"Reset all data","Sesleri etkinleştir / Enable sounds":"Enable sounds",
 "Dil / Language":"Language","Tema Seçimi / Theme Selection":"Theme selection",
 "Temalar arayüzün renklerini, ışıklarını ve görünümünü değiştir.":"Themes change the interface colors, lighting and appearance.",
 "Son antrenmanlar":"Recent sessions","Tuş hata dağılımı":"Key error distribution",
 "WASD antrenman":"WASD sessions","Ortalama doğruluk":"Average accuracy","En iyi aim skoru":"Best aim score",
 "Kapsam":"Scope","Bu tarayıcı":"This browser","Antrenöre dön":"Back to coach",
 "Kişisel Aim profilleri":"Personal Aim profiles","Aim Trainer ayarlarını kaydet, yükle veya sil. Profiller bu tarayıcıda saklanır.":"Save, load or delete Aim Trainer settings. Profiles are stored in this browser."
};
const originalTextNodes=new WeakMap(),originalPlaceholders=new WeakMap(),originalOptions=new WeakMap();
function translateWholeSite(){
 const walker=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT),nodes=[];
 while(walker.nextNode())nodes.push(walker.currentNode);
 nodes.forEach(node=>{
  if(!originalTextNodes.has(node))originalTextNodes.set(node,node.nodeValue);
  const original=originalTextNodes.get(node),trim=original.trim();
  if(!trim)return;
  const translated=lang==="en"?(fullTranslations[trim]||trim):trim;
  node.nodeValue=original.replace(trim,translated);
 });
 document.querySelectorAll("input[placeholder],textarea[placeholder]").forEach(el=>{
  if(!originalPlaceholders.has(el))originalPlaceholders.set(el,el.placeholder);
  const original=originalPlaceholders.get(el);el.placeholder=lang==="en"?(fullTranslations[original]||original):original;
 });
 document.querySelectorAll("option").forEach(el=>{
  if(!originalOptions.has(el))originalOptions.set(el,el.textContent);
  const original=originalOptions.get(el).trim();el.textContent=lang==="en"?(fullTranslations[original]||original):original;
 });
 document.querySelectorAll("[data-tr][data-en]").forEach(el=>{el.textContent=el.dataset[lang]});
}
function setLanguage(language){
 lang=language==="en"?"en":"tr";data.settings.language=lang;document.documentElement.lang=lang;
 document.querySelectorAll("[data-page]").forEach(b=>{b.textContent=tr(b.dataset.page)});
 translateWholeSite();
 $("languageSelect").value=lang;
 $("trainingCoach").textContent=tr("ready");$("reflexStatus").textContent=tr("reflexReady");
 localStorage.setItem(STORE,JSON.stringify(data));
}
$("languageSelect").addEventListener("change",e=>setLanguage(e.target.value));

/* NİŞANGAH */
function updateCrosshair(){
 const enabled=$("crosshairEnabled").checked;
 const color=$("crosshairColor").value;
 const size=$("crosshairSize").value+"px";
 const thickness=$("crosshairThickness").value+"px";
 const dot=$("crosshairDot").value+"px";
 $("crosshair").classList.toggle("disabled",!enabled);
 document.documentElement.style.setProperty("--cross-color",color);
 document.documentElement.style.setProperty("--cross-size",size);
 document.documentElement.style.setProperty("--cross-thickness",thickness);
 document.documentElement.style.setProperty("--cross-dot",dot);
 $("crosshairPreview").style.setProperty("--cross-color",color);
 $("crosshairPreview").style.setProperty("--cross-size",size);
 $("crosshairPreview").style.setProperty("--cross-thickness",thickness);
 $("crosshairPreview").style.setProperty("--cross-dot",dot);
 data.settings.crosshair={enabled,color,size:+$("crosshairSize").value,thickness:+$("crosshairThickness").value,dot:+$("crosshairDot").value};
 localStorage.setItem(STORE,JSON.stringify(data));
}
function crosshairPreset(type){
 const presets={
  valorant:{color:"#ffffff",size:24,thickness:2,dot:3},
  small:{color:"#39ff91",size:12,thickness:2,dot:0},
  large:{color:"#ff4655",size:42,thickness:3,dot:5},
  reset:{color:"#ffffff",size:24,thickness:2,dot:3}
 };
 const p=presets[type];
 $("crosshairColor").value=p.color;$("crosshairSize").value=p.size;
 $("crosshairThickness").value=p.thickness;$("crosshairDot").value=p.dot;
 $("crosshairEnabled").checked=true;updateCrosshair();
}
["crosshairEnabled","crosshairColor","crosshairSize","crosshairThickness","crosshairDot"].forEach(id=>$(id).addEventListener("input",updateCrosshair));

/* WASD */
let trn={active:false,seq:"",pos:0,errors:0,presses:0,start:0,timer:null,errorList:[]};
function clean(s){return s.toUpperCase().replace(/[^WASD]/g,"")}
function randomSequence(){let s="",n=+$("trainingLength").value;for(let i=0;i<n;i++)s+="WASD"[Math.random()*4|0];$("sequenceInput").value=s}
$("sequenceInput").addEventListener("input",e=>{let p=e.target.selectionStart;e.target.value=clean(e.target.value);try{e.target.setSelectionRange(p,p)}catch{}});
function resetTraining(){
 clearInterval(trn.timer);
 trn={active:false,seq:"",pos:0,errors:0,presses:0,start:0,timer:null,errorList:[]};
 $("sequenceDisplay").textContent="Antrenmanı başlat.";$("trainingProgress").style.width="0%";
 $("trainTime").textContent="0.00 sn";$("trainErrors").textContent="0";$("trainAccuracy").textContent="%100";
 $("trainingCoach").textContent=tr("reset");$("trainingResult").classList.remove("show");
 $("trainingError").classList.remove("show");
 ["W","A","S","D"].forEach(k=>$("key"+k).className="kkey "+k.toLowerCase());
}
function startTraining(){
 let seq=clean($("sequenceInput").value);if(!seq)return toast("Önce bir WASD dizisi gir.");
 clearInterval(trn.timer);
 trn={active:true,seq,pos:0,errors:0,presses:0,start:Date.now(),timer:null,errorList:[]};
 $("trainingResult").classList.remove("show");$("trainingError").classList.remove("show");$("errorHistory").replaceChildren();
 $("trainingCoach").textContent=tr("start");
 $("trainErrors").textContent="0";$("trainAccuracy").textContent="%100";
 renderSequence();
 trn.timer=setInterval(()=>$("trainTime").textContent=((Date.now()-trn.start)/1000).toFixed(2)+" sn",50);
}
function renderSequence(){
 $("sequenceDisplay").innerHTML=[...trn.seq].map((k,i)=>`<span class="${i<trn.pos?"passed":i===trn.pos?"current":""}">${k}</span>`).join("");
 $("trainingProgress").style.width=(trn.pos/trn.seq.length*100)+"%";
 ["W","A","S","D"].forEach(k=>$("key"+k).className="kkey "+k.toLowerCase()+(trn.seq[trn.pos]===k?" active":""));
}

/* VALORANT SENARYO KOÇU */
function valorantScenario(pressed,expected){
 const scenarios={
  W:{
   title:lang==="tr"?"İLERİ HAREKET / POSITIONING":"FORWARD MOVEMENT / POSITIONING",
   text:lang==="tr"?"Rakiple bir açıya yaklaşırken W ile gereğinden fazla ilerlersen kendini aynı anda birden fazla rakibe gösterebilirsin.":"Moving too far forward while approaching an angle can expose you to multiple enemies.",
   correct:lang==="tr"?"Ascent A Main gibi dar bir bölgeye girerken önce köşeyi kontrollü temizlemelisin. Senin hatan, pozisyonunu kontrol etmeden ileri hareket etmek.":"When entering a narrow area such as Ascent A Main, clear the angle carefully first. Your mistake was moving forward without checking your position."
  },
  A:{
   title:lang==="tr"?"SOLA HAREKET / STRAFE":"LEFT MOVEMENT / STRAFE",
   text:lang==="tr"?"Rakibin karşısında sola açılırken hareketini kontrol etmen gerekir.":"You need to control your movement when strafing left against an opponent.",
   correct:lang==="tr"?"Rakiple düelloya girdiğinde A ile sola açılıp ateş edeceksen atıştan önce hareketini durdurmalısın. Senin hatan, hareket tuşunu kontrolsüz kullanmak.":"When strafing left with A during a duel, stop your movement before firing. Your mistake was using movement without control."
  },
  S:{
   title:lang==="tr"?"GERİ ÇEKİLME / POSITIONING":"BACKWARD MOVEMENT / POSITIONING",
   text:lang==="tr"?"S tuşunu gereğinden fazla kullanmak rakibe karşı pozisyonunu kaybettirebilir.":"Overusing S can make you lose your position against an opponent.",
   correct:lang==="tr"?"Bir açıyı tutarken rakip seni fark ettiğinde güvenli bir yere çekilmelisin. Senin hatan, geri hareketi plansız kullanmak.":"When an enemy spots you while holding an angle, retreat to a safe position. Your mistake was moving backward without a plan."
  },
  D:{
   title:lang==="tr"?"SAĞA HAREKET / STRAFE":"RIGHT MOVEMENT / STRAFE",
   text:lang==="tr"?"Sağa açılırken nişangahını rakibin kafasının geleceği seviyede tutmalısın.":"When strafing right, keep your crosshair at likely head level.",
   correct:lang==="tr"?"Bir köşeyi sağa doğru temizlerken crosshair'ini duvarın çok aşağısında tutarsan rakibi gördüğünde nişanını yukarı kaldırman gerekir. Senin hatan, nişangah konumunu korumamak.":"When clearing a corner to the right, keep your crosshair at head height. Your mistake was not maintaining crosshair placement."
  }
 };
 const item=scenarios[expected];
 return `<strong class="red">${item.title}</strong><br>${item.text}<br><br>
 <strong class="green">${lang==="tr"?"VALORANT MAÇ SENARYOSU":"VALORANT MATCH SCENARIO"}</strong><br>
 ${item.correct}<br><br>
 <strong>${lang==="tr"?"Senin yaptığın:":"What you did:"}</strong> ${pressed} ${lang==="tr"?"tuşuna bastın.":"key pressed."}<br>
 <strong>${lang==="tr"?"Yapman gereken:":"What you should do:"}</strong> ${expected} ${lang==="tr"?"tuşuna basmalıydın.":"was the expected key."}`;
}
function difficultyAdvice(expected){
 const previous=trn.seq[trn.pos-1],next=trn.seq[trn.pos+1];
 const opposite={W:"S",S:"W",A:"D",D:"A"};
 if(previous&&opposite[previous]===expected)return lang==="tr"?"Ters yöne geçiş: önce önceki tuşu bırak, ardından bu tuşa kısa ve net bas.":"Opposite-direction switch: release the previous key, then tap this key cleanly.";
 if(previous===expected)return lang==="tr"?"Ardışık aynı tuş: tuşu basılı tutmak yerine kısa dokunuşlar yap.":"Repeated key: use separate short taps instead of holding it down.";
 if(next&&next!==expected)return lang==="tr"?"Sonraki tuşa geçmeden önce bu tuşu tamamen bırak; hareketleri tek tek yap.":"Release this key fully before moving to the next one; separate the inputs.";
 return lang==="tr"?"Tuşun konumuna odaklan ve gereğinden uzun basma.":"Focus on the key position and avoid holding it longer than needed.";
}
function showTrainingError(pressed,expected,good=false){
 const panel=$("trainingError");
 if(good&&trn.errorList.length){
  $("trainingCoach").textContent=tr("correctAdvice");
  return;
 }
 panel.classList.toggle("good",good);panel.classList.add("show");
 $("errorTitle").textContent=good?"✓ "+tr("correct"):"⚠ "+tr("wrong");
 $("wrongKeyBubble").textContent=pressed;$("expectedKeyBubble").textContent=expected;
 $("wrongKeyBubble").style.background=good?"#50e3a4":"#ff405f";
 $("wrongKeyBubble").style.color=good?"#061c15":"white";
 $("errorInfo").innerHTML=good?
 `<strong class="green">${tr("correctAdvice")}</strong>`:
 `${valorantScenario(pressed,expected)}<br><br><strong class="green">${lang==="tr"?"Düzeltme:":"Correction:"}</strong> ${difficultyAdvice(expected)}`;
 if(!good){
  trn.errorList.unshift({pressed,expected});
  if(trn.errorList.length>60)trn.errorList.length=60;
  const counts={};trn.errorList.forEach(item=>{const key=item.pressed+" → "+item.expected;counts[key]=(counts[key]||0)+1});
  const top=Object.entries(counts).sort((a,b)=>b[1]-a[1]).slice(0,3);
  $("errorHistory").innerHTML=top.map(([label,count])=>`<span class="errorChip">${label} · ${count}×</span>`).join("")+(trn.errorList.length>3?`<span class="errorChip">+${trn.errorList.length-3} ${lang==="tr"?"diğer hata":"more errors"}</span>`:"");
 }
}
function trainingKey(k){
 if(!trn.active)return;
 trn.presses++;
 if(k===trn.seq[trn.pos]){
  trn.pos++;sound();showTrainingError(k,k,true);
  $("trainingCoach").textContent=tr("correctAdvice");
  $("key"+k).classList.add("correct");
 }else{
  trn.errors++;data.keyErrors[trn.seq[trn.pos]]++;sound(true);
  showTrainingError(k,trn.seq[trn.pos]);
  $("trainingCoach").textContent=tr("wrongAdvice");
 }
 $("trainErrors").textContent=trn.errors;
 $("trainAccuracy").textContent="%"+Math.max(0,Math.round((trn.presses-trn.errors)/trn.presses*100));
 if(trn.pos>=trn.seq.length){finishTraining();return}
 renderSequence();
}
function finishTraining(){
 trn.active=false;clearInterval(trn.timer);
 let time=(Date.now()-trn.start)/1000;
 let acc=Math.max(0,Math.round((trn.presses-trn.errors)/trn.presses*100));
 data.sessions.push({date:new Date().toISOString(),time,accuracy:acc,errors:trn.errors,sequence:trn.seq});
 data.xp+=Math.max(10,Math.round(acc/2));
 let day=new Date().toISOString().slice(0,10);data.days[day]=(data.days[day]||0)+1;save();
 $("trainingProgress").style.width="100%";
 $("trainingCoach").textContent=tr("completed");
 $("trainingResultText").innerHTML=`${time.toFixed(2)} seconds · ${acc}% accuracy · ${trn.errors} errors`;
 $("trainingResult").classList.add("show");
}

/* REFLEKS */
function challenge(v){let per=v<=5?2400:v<=10?1900:v<=15?1500:v<=20?1100:v<=25?800:v<=30?550:350;return{count:v,per,total:v*per}}
function updateReflexSettings(){let v=+$("reflexSlider").value,s=challenge(v);$("reflexDifficultyLabel").textContent=v+" "+(lang==="tr"?"harf":"letters");$("reflexCount").textContent=v;$("reflexDuration").textContent=(s.per/1000).toFixed(2)+" sn";$("reflexTotal").textContent=(lang==="tr"?"Tahmini test süresi: ":"Estimated test time: ")+(s.total/1000).toFixed(1)+" seconds."}
$("reflexSlider").addEventListener("input",updateReflexSettings);
let rx={active:false,ready:false,index:0,correct:0,wrong:0,seq:[],duration:0,start:0,timer:null,results:[],countdown:null};
function resetReflex(){
 clearTimeout(rx.timer);clearInterval(rx.countdown);rx.active=false;rx.ready=false;
 $("reflexStart").disabled=false;$("reflexLetter").textContent="READY";
 $("reflexStatus").textContent=tr("reflexReady");$("reflexProgress").style.width="0%";
 $("reflexCorrect").textContent="0";$("reflexWrong").textContent="0";
 $("reflexAverage").textContent="-";$("reflexResult").classList.remove("show");
}
function startReflex(){
 clearTimeout(rx.timer);clearInterval(rx.countdown);
 let s=challenge(+$("reflexSlider").value);
 rx={active:true,ready:false,index:0,correct:0,wrong:0,seq:Array.from({length:s.count},()=>"WASD"[Math.random()*4|0]),duration:s.per,start:0,timer:null,results:[],countdown:null};
 $("reflexStart").disabled=true;$("reflexResult").classList.remove("show");
 $("reflexCorrect").textContent="0";$("reflexWrong").textContent="0";$("reflexAverage").textContent="-";
 let n=3;$("reflexLetter").textContent=n;$("reflexStatus").textContent=lang==="tr"?"Hazırlan!":"Get ready!";
 rx.countdown=setInterval(()=>{n--;if(n>0)$("reflexLetter").textContent=n;else{clearInterval(rx.countdown);nextReflex()}},700);
}
function nextReflex(){
 if(!rx.active)return;if(rx.index>=rx.seq.length){finishReflex();return}
 rx.ready=true;$("reflexLetter").textContent=rx.seq[rx.index];
 $("reflexStatus").textContent=`${rx.index+1}/${rx.seq.length} · ${rx.seq[rx.index]}`;
 $("reflexProgress").style.width=(rx.index/rx.seq.length*100)+"%";rx.start=performance.now();
 rx.timer=setTimeout(()=>{if(!rx.active)return;rx.wrong++;$("reflexWrong").textContent=rx.wrong;rx.ready=false;nextReflex()},rx.duration);
}
function reflexKey(k){
 if(!rx.active||!rx.ready||!rx.start)return;
 if(k!==rx.seq[rx.index]){rx.wrong++;$("reflexWrong").textContent=rx.wrong;sound(true);return}
 clearTimeout(rx.timer);let elapsed=performance.now()-rx.start;rx.ready=false;
 rx.correct++;rx.results.push(elapsed);sound();
 $("reflexCorrect").textContent=rx.correct;$("reflexWrong").textContent=rx.wrong;
 rx.index++;nextReflex();
}
function finishReflex(){
 rx.active=false;rx.ready=false;$("reflexStart").disabled=false;$("reflexLetter").textContent="✓";
 $("reflexStatus").textContent=tr("reflexDone");$("reflexProgress").style.width="100%";
 let avg=rx.results.length?Math.round(rx.results.reduce((a,b)=>a+b,0)/rx.results.length):0;
 $("reflexAverage").textContent=avg?avg+" ms":"-";
 $("reflexResultText").innerHTML=`${rx.correct} correct · ${rx.wrong} errors or missed<br>Average reaction: ${avg||"-"} ms`;
 $("reflexResult").classList.add("show");data.xp+=Math.max(5,Math.round(rx.correct/2));save();
}

/* KLAVYE */
document.addEventListener("keydown",e=>{
 const k=e.key.toUpperCase();
 if(!["W","A","S","D"].includes(k)||e.repeat)return;
 const tag=e.target.tagName;
 const editable=e.target.isContentEditable||["INPUT","TEXTAREA","SELECT"].includes(tag);
 if(editable)return;
 if(gameActive&&!gamePaused)return;
 if(trn.active&&$("training").classList.contains("active")){e.preventDefault();trainingKey(k);return}
 if(rx.active&&rx.ready&&$("reflex").classList.contains("active")){e.preventDefault();reflexKey(k)}
});

/* 3D AIM TRAINER */
let THREE,renderer,scene,camera,raycaster;
let gameReady=false,gameActive=false,gamePaused=false;
let targets=[],keys={},lastFrame=0,gameTimer=null,raf=0;
let hits=0,misses=0,shots=0,score=0,timeLeft=60;
let preset="classic",playerHeight=1.7,mouseSensitivity=1;
let weapon,muzzleLight,muzzleFlash;
let impactMarks=[],tracers=[],weaponRecoil=0;
const presets={
 classic:{count:10,size:.35,movement:"none",duration:60,health:1},
 grid:{count:15,size:.45,movement:"none",duration:60,health:1},
 micro:{count:12,size:.16,movement:"none",duration:60,health:1},
 flick:{count:10,size:.28,movement:"fast",duration:45,health:1},
 tracking:{count:10,size:.38,movement:"slow",duration:60,health:1},
 custom:{count:10,size:.35,movement:"none",duration:60,health:1}
};
function selectPreset(name){
 preset=name;let p=presets[name];
 $("aimCount").value=p.count;$("aimSize").value=p.size;$("aimMovement").value=p.movement;$("aimDuration").value=p.duration;$("aimHealth").value=p.health;
 document.querySelectorAll(".preset").forEach(b=>b.classList.toggle("selected",b.dataset.preset===name));updateAimLabels();
}
$("presetGrid").addEventListener("click",e=>{let b=e.target.closest("[data-preset]");if(b)selectPreset(b.dataset.preset)});
function updateAimLabels(){
 let size=+$("aimSize").value;$("aimSizeLabel").textContent=size<.22?"Çok küçük":size<.32?"Küçük":size<.45?"Normal":"Büyük";
 $("sensitivityLabel").textContent=$("sensitivity").value+"x";
 $("aimCountLabel").textContent=$("aimCount").value;
 $("aimDurationLabel").textContent=$("aimDuration").value+" sn";
}
["aimSize","sensitivity","aimCount","aimDuration"].forEach(id=>$(id).addEventListener("input",()=>{updateAimLabels();if(id==="aimCount"||id==="aimDuration")preset="custom"}));

async function init3D(){
 if(gameReady)return;
 THREE=await import("https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js");
 const canvas=$("gameCanvas");
 renderer=new THREE.WebGLRenderer({canvas,antialias:true});
 renderer.setPixelRatio(Math.min(devicePixelRatio,2));renderer.setSize(canvas.clientWidth,canvas.clientHeight,false);
 renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;renderer.outputColorSpace=THREE.SRGBColorSpace;
 scene=new THREE.Scene();scene.background=new THREE.Color(0x9db6cc);scene.fog=new THREE.Fog(0x9db6cc,25,85);
 camera=new THREE.PerspectiveCamera(85,canvas.clientWidth/canvas.clientHeight,.05,150);
 camera.position.set(0,playerHeight,8);camera.rotation.order="YXZ";raycaster=new THREE.Raycaster();raycaster.far=100;
 buildRoom();scene.add(new THREE.HemisphereLight(0xd9efff,0x263548,2));
 const sun=new THREE.DirectionalLight(0xffffff,2.2);sun.position.set(-8,15,10);sun.castShadow=true;scene.add(sun);
 createWeapon();window.addEventListener("resize",resize3D);gameReady=true;draw3D();
}
function buildRoom(){
 const floor=new THREE.Mesh(new THREE.PlaneGeometry(100,100),new THREE.MeshStandardMaterial({color:0x293b4d,roughness:.9}));
 floor.rotation.x=-Math.PI/2;floor.position.y=0;floor.receiveShadow=true;scene.add(floor);
 const wallMat=new THREE.MeshStandardMaterial({color:0x41576c,roughness:.9});
 function wall(x,y,z,w,h,d){
  const m=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),wallMat);m.position.set(x,y,z);
  m.receiveShadow=true;m.castShadow=true;m.userData.isWall=true;scene.add(m);
 }
 wall(0,5,-24,50,10,1);wall(-25,5,0,1,10,50);wall(25,5,0,1,10,50);wall(0,5,25,50,10,1);
 const panelMat=new THREE.MeshStandardMaterial({color:0x25394d,roughness:.7});
 for(let x=-20;x<=20;x+=5){const p=new THREE.Mesh(new THREE.BoxGeometry(2.8,4,.2),panelMat);p.position.set(x,3.5,-23.35);scene.add(p)}
 const grid=new THREE.GridHelper(100,50,0x68839a,0x40566d);grid.position.y=.012;scene.add(grid);
 for(let x=-15;x<=15;x+=10){const l=new THREE.PointLight(0x8edfff,35,18);l.position.set(x,7,-4);scene.add(l)}
}
function createWeapon(){
 weapon=new THREE.Group();
 const dark=new THREE.MeshStandardMaterial({color:0x171e29,metalness:.8,roughness:.3});
 const metal=new THREE.MeshStandardMaterial({color:0x586879,metalness:.9,roughness:.25});
 const gripMat=new THREE.MeshStandardMaterial({color:0x10151d,roughness:.8});
 const body=new THREE.Mesh(new THREE.BoxGeometry(.19,.17,.48),dark);weapon.add(body);
 const barrel=new THREE.Mesh(new THREE.CylinderGeometry(.045,.055,.38,12),metal);barrel.rotation.x=Math.PI/2;barrel.position.set(0,.025,-.36);weapon.add(barrel);
 const top=new THREE.Mesh(new THREE.BoxGeometry(.13,.055,.28),metal);top.position.set(0,.105,-.12);weapon.add(top);
 const grip=new THREE.Mesh(new THREE.BoxGeometry(.13,.28,.16),gripMat);grip.position.set(0,-.19,.08);grip.rotation.x=-.18;weapon.add(grip);
 const sight=new THREE.Mesh(new THREE.BoxGeometry(.045,.045,.06),dark);sight.position.set(0,.16,-.2);weapon.add(sight);
 muzzleFlash=new THREE.Mesh(new THREE.SphereGeometry(.09,12,8),new THREE.MeshBasicMaterial({color:0xffe18a}));
 muzzleFlash.position.set(0,.025,-.58);muzzleFlash.visible=false;weapon.add(muzzleFlash);
 muzzleLight=new THREE.PointLight(0xffb347,0,3);muzzleLight.position.set(0,.03,-.62);weapon.add(muzzleLight);
 weapon.position.set(.34,-.3,-.62);camera.add(weapon);scene.add(camera);
}
function resize3D(){
 if(!renderer||!camera)return;
 const c=$("gameCanvas"),w=c.clientWidth,h=c.clientHeight;if(!w||!h)return;
 renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix();
}
function createTarget(){
 const size=+$("aimSize").value;
 const mesh=new THREE.Mesh(new THREE.SphereGeometry(size,24,18),new THREE.MeshStandardMaterial({color:$("aimTargetColor").value,emissive:new THREE.Color($("aimTargetColor").value).multiplyScalar(.22),emissiveIntensity:.6,roughness:.3,metalness:.1}));
 let x=0,y=0,z=0,valid=false;
 for(let attempt=0;attempt<2500;attempt++){
  x=(Math.random()-.5)*27;y=1.5+Math.random()*5;z=-5-Math.random()*17;
  valid=targets.every(o=>new THREE.Vector3(x,y,z).distanceTo(o.position)>=size+o.geometry.parameters.radius+1.15);
  if(valid)break;
 }
 if(!valid){mesh.geometry.dispose();mesh.material.dispose();return null}
 mesh.position.set(x,y,z);mesh.castShadow=true;
 mesh.userData={health:+$("aimHealth").value,baseX:x,baseY:y,baseZ:z,phase:Math.random()*6.28,speed:.7+Math.random()*1.2};
 scene.add(mesh);targets.push(mesh);
}
function updateAimTargetColor(){
 const color=$("aimTargetColor").value;data.settings.aimTargetColor=color;
 const base=new THREE.Color(color);
 targets.forEach(t=>{t.material.color.copy(base);t.material.emissive.copy(base).multiplyScalar(.22)});
 localStorage.setItem(STORE,JSON.stringify(data));
}
$("aimTargetColor").addEventListener("input",updateAimTargetColor);
function clearTargets(){targets.forEach(t=>{scene.remove(t);t.geometry.dispose();t.material.dispose()});targets=[]}
function clearMarks(){
 impactMarks.forEach(m=>{scene.remove(m);m.traverse(o=>{if(o.geometry)o.geometry.dispose();if(o.material)o.material.dispose()})});impactMarks=[];
}
function clearTracers(){tracers.forEach(t=>{scene.remove(t.line);t.line.geometry.dispose();t.line.material.dispose()});tracers=[]}
function spawnTargets(){clearTargets();let n=Math.min(15,Math.max(1,+$("aimCount").value||10));for(let i=0;i<n;i++)createTarget()}
async function beginAim(){
 try{
  await init3D();
  if(gameActive)resetAim(false);
  gameActive=true;gamePaused=false;hits=0;misses=0;shots=0;score=0;
  timeLeft=+$("aimDuration").value;camera.position.set(0,playerHeight,8);camera.rotation.set(0,0,0);
  keys={};mouseSensitivity=+$("sensitivity").value;weaponRecoil=0;
  clearMarks();clearTracers();spawnTargets();updateAimHud();
  $("aimResult").classList.remove("show");$("gameOverlay").classList.add("hidden");
  $("overlayButton").textContent="DEVAM ET";$("overlayReset").style.display="inline-block";
  $("gameCanvas").requestPointerLock();
  clearInterval(gameTimer);
  gameTimer=setInterval(()=>{if(!gameActive||gamePaused)return;timeLeft--;updateAimHud();if(timeLeft<=0)finishAim()},1000);
  lastFrame=0;cancelAnimationFrame(raf);raf=requestAnimationFrame(loop3D);
 }catch(err){
  $("overlayTitle").textContent="3D YÜKLENEMEDİ";
  $("overlayText").textContent="WebGL desteklenmiyor olabilir. "+err.message;
  $("gameOverlay").classList.remove("hidden");
 }
}
function updateAimHud(){
 $("aimHits").textContent=hits;$("aimMisses").textContent=misses;
 $("aimAccuracy").textContent="%"+(shots?Math.round((shots-misses)/shots*100):0);
 $("aimTime").textContent=timeLeft;$("aimScore").textContent=score;
}
function loop3D(t){
 if(!gameActive||gamePaused)return;
 if(!lastFrame)lastFrame=t;const dt=Math.min((t-lastFrame)/1000,.04);lastFrame=t;
 const move=new THREE.Vector3(),forward=new THREE.Vector3();
 camera.getWorldDirection(forward);forward.y=0;forward.normalize();
 const right=new THREE.Vector3().setFromMatrixColumn(camera.matrix,0);right.y=0;right.normalize();
 if(keys.w)move.add(forward);if(keys.s)move.sub(forward);
 if(keys.d)move.add(right);if(keys.a)move.sub(right);
 if(move.lengthSq()>0){move.normalize().multiplyScalar(8*dt);camera.position.add(move);camera.position.x=THREE.MathUtils.clamp(camera.position.x,-22,22);camera.position.z=THREE.MathUtils.clamp(camera.position.z,-21,20)}
 const movement=$("aimMovement").value;
 if(movement!=="none"){
  const speed=movement==="fast"?2.8:1.1;
  targets.forEach((o,index)=>{
   const next=new THREE.Vector3(o.userData.baseX+Math.sin(t/600*o.userData.speed+o.userData.phase)*speed,o.userData.baseY+Math.sin(t/450+o.userData.phase)*speed*.4,o.userData.baseZ);
   let collision=false;
   for(let j=0;j<targets.length;j++){if(j===index)continue;const other=targets[j];if(next.distanceTo(other.position)<o.geometry.parameters.radius+other.geometry.parameters.radius+1.15){collision=true;break}}
   if(!collision)o.position.copy(next);
  });
 }
 if(weapon){weapon.position.x=.34;weapon.position.y=-.3+weaponRecoil;weapon.position.z=-.62;weaponRecoil=Math.min(0,weaponRecoil+dt*1.5)}
 renderer.render(scene,camera);
 tracers=tracers.filter(tr=>{
  tr.life-=dt;tr.line.material.opacity=Math.max(0,tr.life/.16);
  if(tr.life<=0){scene.remove(tr.line);tr.line.geometry.dispose();tr.line.material.dispose();return false}return true;
 });
 raf=requestAnimationFrame(loop3D);
}
function addTracer(start,end){
 const geo=new THREE.BufferGeometry().setFromPoints([start,end]);
 const line=new THREE.Line(geo,new THREE.LineBasicMaterial({color:0xffdf8b,transparent:true,opacity:1}));
 scene.add(line);tracers.push({line,life:.16});
}
function addWallMark(point,normal){
 const group=new THREE.Group(),red=new THREE.LineBasicMaterial({color:0xff263f,depthTest:false});
 const size=.19,up=new THREE.Vector3(0,1,0);
 if(Math.abs(normal.dot(up))>.92)up.set(1,0,0);
 const right=new THREE.Vector3().crossVectors(up,normal).normalize();
 const vertical=new THREE.Vector3().crossVectors(normal,right).normalize();
 const center=point.clone().add(normal.clone().multiplyScalar(.025));
 function slash(a,b){const line=new THREE.Line(new THREE.BufferGeometry().setFromPoints([a,b]),red.clone());line.renderOrder=10;group.add(line)}
 slash(center.clone().addScaledVector(right,-size).addScaledVector(vertical,-size),center.clone().addScaledVector(right,size).addScaledVector(vertical,size));
 slash(center.clone().addScaledVector(right,-size).addScaledVector(vertical,size),center.clone().addScaledVector(right,size).addScaledVector(vertical,-size));
 scene.add(group);impactMarks.push(group);
}
function flashWeapon(){
 if(!muzzleFlash)return;muzzleFlash.visible=true;muzzleLight.intensity=5;weaponRecoil=-.055;
 clearTimeout(flashWeapon.timer);
 flashWeapon.timer=setTimeout(()=>{if(muzzleFlash)muzzleFlash.visible=false;if(muzzleLight)muzzleLight.intensity=0},65);
}
function shoot3D(){
 if(!gameActive||gamePaused||document.pointerLockElement!==$("gameCanvas"))return;
 shots++;flashWeapon();raycaster.setFromCamera(new THREE.Vector2(0,0),camera);
 const targetHits=raycaster.intersectObjects(targets,false);
 const walls=scene.children.filter(o=>o.userData&&o.userData.isWall);
 const wallHits=raycaster.intersectObjects(walls,false);
 const origin=new THREE.Vector3();weapon.getWorldPosition(origin);
 let end;
 if(targetHits.length&&(!wallHits.length||targetHits[0].distance<wallHits[0].distance)){
  const target=targetHits[0].object;end=targetHits[0].point.clone();addTracer(origin,end);
  target.userData.health--;target.material.color.set(0xffd166);
  setTimeout(()=>{if(target.parent)target.material.color.set(0xff405f)},90);
  score+=25;
  if(target.userData.health<=0){
   scene.remove(target);targets=targets.filter(x=>x!==target);
   target.geometry.dispose();target.material.dispose();hits++;score+=75;createTarget();
   $("hitmarker").classList.remove("show");void $("hitmarker").offsetWidth;$("hitmarker").classList.add("show");sound();
  }else sound();
 }else if(wallHits.length){
  const hit=wallHits[0];end=hit.point.clone();addTracer(origin,end);
  addWallMark(hit.point,hit.face.normal.clone().transformDirection(hit.object.matrixWorld));
  misses++;sound(true);
 }else{
  end=new THREE.Vector3();camera.getWorldDirection(end);end.multiplyScalar(35).add(camera.position);
  addTracer(origin,end);misses++;sound(true);
 }
 updateAimHud();
}
function showAimOverlay(title,message,buttonText){
 $("overlayTitle").textContent=title;$("overlayText").textContent=message;
 $("overlayButton").textContent=buttonText;$("overlayReset").style.display="inline-block";
 $("gameOverlay").classList.remove("hidden");
}
function pauseAim(){
 if(!gameActive)return;gamePaused=true;keys={};cancelAnimationFrame(raf);
 if(document.pointerLockElement)document.exitPointerLock();
 showAimOverlay("DURAKLATILDI","Oyun duraklatıldı. Devam etmek veya skorları ve atış izlerini temizlemek için seçim yap.","DEVAM ET");
}
function resetAim(release=true){
 gameActive=false;gamePaused=false;clearInterval(gameTimer);cancelAnimationFrame(raf);keys={};
 if(document.pointerLockElement&&release)document.exitPointerLock();
 if(gameReady){clearTargets();clearMarks();clearTracers();if(camera){camera.position.set(0,playerHeight,8);camera.rotation.set(0,0,0)}draw3D()}
 hits=0;misses=0;shots=0;score=0;timeLeft=+$("aimDuration").value;updateAimHud();
 $("aimResult").classList.remove("show");$("overlayTitle").textContent="ANTRENMAN SIFIRLANDI";
 $("overlayText").textContent="Skor, hedefler ve bütün kırmızı atış izleri silindi.";
 $("overlayButton").textContent="YENİDEN BAŞLAT";$("overlayReset").style.display="none";
 $("gameOverlay").classList.remove("hidden");
}
function finishAim(){
 if(!gameActive)return;gameActive=false;gamePaused=false;clearInterval(gameTimer);cancelAnimationFrame(raf);
 if(document.pointerLockElement)document.exitPointerLock();
 const acc=shots?Math.round((shots-misses)/shots*100):0;
 data.aimGames.push({date:new Date().toISOString(),hits,misses,accuracy:acc,score});
 data.xp+=Math.max(5,Math.round(score/25));save();
 $("aimResultText").innerHTML=`<b>${score} puan</b><br>${hits} hedef · ${misses} ıskalama<br>%${acc} isabet`;
 $("aimResult").classList.add("show");
 showAimOverlay("ANTRENMAN TAMAMLANDI","Sonuçların kaydedildi. Yeni oyun başlatırsan atış izleri temizlenir.","TEKRAR OYNA");
 $("aimAdvice").textContent=acc>=85?"Çok iyi isabet oranı. Daha küçük hedeflerle çalışmayı deneyebilirsin.":acc>=60?"Güzel gidiyorsun. Hedefi takip ederken crosshair'i sakin tut.":"Önce hedefe nişan al, sonra ateş et.";
 draw3D();
}
function draw3D(){if(renderer&&scene&&camera)renderer.render(scene,camera)}
async function toggleFullscreen(){
 const frame=$("gameFrame");
 try{
  if(!document.fullscreenElement)await frame.requestFullscreen();
  else await document.exitFullscreen();
 }catch(err){toast("Tam ekran açılamadı. F tuşunu deneyebilirsin.")}
}
document.addEventListener("fullscreenchange",()=>{
 $("fullscreenBtn").textContent=document.fullscreenElement?"⛶ TAM EKRANDAN ÇIK":"⛶ TAM EKRAN";
 setTimeout(resize3D,100);
});
document.addEventListener("pointerlockchange",()=>{
 if(!gameActive)return;
 const locked=document.pointerLockElement===$("gameCanvas");
 if(!locked&&!gamePaused){gamePaused=true;keys={};cancelAnimationFrame(raf);showAimOverlay("DURAKLATILDI","Fare kilidi açıldı. Devam etmek veya sıfırlamak için aşağıdaki düğmeleri kullan.","DEVAM ET")}
 else if(locked){gamePaused=false;lastFrame=0;$("gameOverlay").classList.add("hidden");cancelAnimationFrame(raf);raf=requestAnimationFrame(loop3D)}
});
document.addEventListener("mousemove",e=>{
 if(!gameActive||gamePaused||document.pointerLockElement!==$("gameCanvas"))return;
 camera.rotation.y-=e.movementX*.002*mouseSensitivity;
 camera.rotation.x-=e.movementY*.002*mouseSensitivity;
 camera.rotation.x=THREE.MathUtils.clamp(camera.rotation.x,-1.45,1.45);
});
let adminSequence="",adminLastKeyAt=0;
const adminKeyMap={KeyB:"b",KeyL:"l",KeyA:"a",KeyZ:"z",KeyY:"y",Digit1:"1",Digit2:"2",KeyV:"v",KeyU:"u"};
window.addEventListener("keydown",e=>{
 if(!$("coach")?.classList.contains("active")){adminSequence="";return}
 if(e.ctrlKey||e.altKey||e.metaKey||e.isComposing)return;
 const ch=(e.key&&e.key.length===1?e.key:adminKeyMap[e.code]||"").toLowerCase();
 if(!ch)return;
 const now=Date.now();
 if(now-adminLastKeyAt>5000)adminSequence="";
 adminLastKeyAt=now;
 adminSequence=(adminSequence+ch).slice(-12);
 if(adminSequence.endsWith("blazy12yavuz")){
  adminSequence="";
  e.preventDefault();
  e.stopImmediatePropagation();
  showPage("admin");
  toast("Yönetici paneli açıldı.");
 }
},true);
document.addEventListener("keydown",e=>{
 const k=e.key.toLowerCase();
 if(k==="f"&&gameActive&&!e.repeat){e.preventDefault();toggleFullscreen();return}
 if(["w","a","s","d"].includes(k)&&gameActive&&!gamePaused){
  if(!["INPUT","TEXTAREA","SELECT"].includes(e.target.tagName)){
   keys[k]=true;if(document.pointerLockElement===$("gameCanvas"))e.preventDefault();
  }
 }
 if(k==="escape"&&gameActive&&!gamePaused){pauseAim()}
});
document.addEventListener("keyup",e=>{const k=e.key.toLowerCase();if(k in keys)keys[k]=false});
window.addEventListener("blur",()=>{keys={}});
$("gameCanvas").addEventListener("mousedown",e=>{if(e.button===0)shoot3D()});
$("gameCanvas").addEventListener("click",()=>{
 if(gameActive&&!gamePaused&&document.pointerLockElement!==$("gameCanvas"))$("gameCanvas").requestPointerLock();
});

/* İSTATİSTİK VE ANTRENÖR */
function refreshCoach(){
 const ss=data.sessions;
 if(!ss.length){$("coachAnalysis").textContent=tr("coachEmpty");$("keyAnalysis").textContent="Henüz veri yok.";return}
 const avg=Math.round(ss.reduce((a,s)=>a+s.accuracy,0)/ss.length);
 $("coachAnalysis").textContent=`${ss.length} WASD ${lang==="tr"?"antrenmanı yaptın. Ortalama doğruluğun":"sessions completed. Average accuracy"} %${avg}. `+(avg>=95?"Çok iyi gidiyorsun.":avg>=80?"Gelişimin iyi.":"Bir süre doğruluğa odaklan.");
 const entries=Object.entries(data.keyErrors).sort((a,b)=>b[1]-a[1]);const weak=entries.filter(x=>x[1]>=2);
 $("keyAnalysis").innerHTML=weak.length?weak.map(x=>`${x[0]} tuşu: ${x[1]} hata`).join("<br>"):"Şu an belirgin bir tuş sorunu yok.";
}
function renderStats(){
 const ss=data.sessions,avg=ss.length?Math.round(ss.reduce((a,s)=>a+s.accuracy,0)/ss.length):0;
 $("statSessions").textContent=ss.length;$("statAccuracy").textContent="%"+avg;
 $("statAim").textContent=data.aimGames.reduce((m,x)=>Math.max(m,x.score),0);
 $("historyList").innerHTML=ss.slice().reverse().slice(0,15).map(s=>`<div class="stat" style="margin:6px 0"><b>%${s.accuracy} doğruluk</b><span class="small">${new Date(s.date).toLocaleString(lang==="tr"?"tr-TR":"en-US")} · ${s.time.toFixed(2)} sn · ${s.errors} hata</span></div>`).join("")||"Henüz kayıt yok.";
 const max=Math.max(1,...Object.values(data.keyErrors));
 $("keyBars").innerHTML=Object.entries(data.keyErrors).map(([k,v])=>`<div class="barrow"><b>${k}</b><div class="bar"><div style="width:${v/max*100}%"></div></div><span>${v}</span></div>`).join("");
}
function renderAll(){
 const ss=data.sessions,avg=ss.length?Math.round(ss.reduce((a,s)=>a+s.accuracy,0)/ss.length):0;
 $("level").textContent=level();$("xp").textContent=data.xp;$("sessionCount").textContent=ss.length;
 $("homeSessions").textContent=ss.length;$("homeAccuracy").textContent="%"+avg;$("homeXP").textContent=data.xp;
 $("homeLast").textContent=ss.length?`%${ss[ss.length-1].accuracy} doğruluk · ${ss[ss.length-1].time.toFixed(2)} saniye`:"Henüz kayıt yok.";
 $("homeCoach").textContent=ss.length?avg>=90?"Güzel gidiyorsun. Performansını koru.":"Bir sonraki antrenmanda doğruluğa odaklan.":"İlk antrenmanını tamamla.";
 $("soundEnabled").checked=data.settings.sound;renderStats();
}
$("soundEnabled").addEventListener("change",()=>{data.settings.sound=$("soundEnabled").checked;save()});
function getAimProfile(){return {count:+$("aimCount").value,size:+$("aimSize").value,movement:$("aimMovement").value,duration:+$("aimDuration").value,health:+$("aimHealth").value,sensitivity:+$("sensitivity").value,targetColor:$("aimTargetColor").value,crosshair:{enabled:$("crosshairEnabled").checked,color:$("crosshairColor").value,size:+$("crosshairSize").value,thickness:+$("crosshairThickness").value,dot:+$("crosshairDot").value}}}
function refreshAimProfiles(){
 const select=$("profileSelect"),current=select.value;select.replaceChildren(new Option("Profil seç",""));
 const profiles=data.settings.profiles||{};
 Object.keys(profiles).sort((a,b)=>a.localeCompare(b)).forEach(name=>select.add(new Option(name,name)));
 if(profiles[current])select.value=current;
}
function saveAimProfile(){
 const name=$("profileName").value.trim();if(!name)return toast("Önce profil adı yaz.");
 data.settings.profiles=data.settings.profiles||{};data.settings.profiles[name]=getAimProfile();save();refreshAimProfiles();$("profileSelect").value=name;toast("Profil kaydedildi.");
}
function loadAimProfile(){
 const name=$("profileSelect").value,p=data.settings.profiles?.[name];if(!p)return toast("Bir profil seç.");
 $("aimCount").value=Math.min(15,Math.max(1,p.count||10));$("aimSize").value=p.size||.35;$("aimMovement").value=p.movement||"none";$("aimDuration").value=Math.min(120,Math.max(15,p.duration||60));$("aimHealth").value=p.health||1;$("sensitivity").value=p.sensitivity||1;$("aimTargetColor").value=p.targetColor||"#ff405f";updateAimTargetColor();
 if(p.crosshair){$("crosshairEnabled").checked=!!p.crosshair.enabled;$("crosshairColor").value=p.crosshair.color||"#ffffff";$("crosshairSize").value=p.crosshair.size||24;$("crosshairThickness").value=p.crosshair.thickness||2;$("crosshairDot").value=p.crosshair.dot??3;updateCrosshair()}
 preset="custom";updateAimLabels();toast("Profil yüklendi.");
}
function deleteAimProfile(){
 const name=$("profileSelect").value;if(!name||!data.settings.profiles?.[name])return toast("Silmek için profil seç.");
 delete data.settings.profiles[name];save();refreshAimProfiles();toast("Profil silindi.");
}
function clearAllData(){
 if(!confirm("Bütün antrenman kayıtları silinsin mi?"))return;
 const settings={...data.settings};data=defaults();data.settings=settings;save();toast("Veriler sıfırlandı");
}

/* BAŞLANGIÇ */
function loadSettings(){
 setThemeMode(data.settings.theme||"valorant");
 $("languageSelect").value=data.settings.language||"en";
 $("aimTargetColor").value=data.settings.aimTargetColor||"#ff405f";
 setLanguage(data.settings.language||"en");
 const c=data.settings.crosshair||defaults().settings.crosshair;
 $("crosshairEnabled").checked=c.enabled;
 $("crosshairColor").value=c.color;
 $("crosshairSize").value=c.size;
 $("crosshairThickness").value=c.thickness;
 $("crosshairDot").value=c.dot;
 updateCrosshair();
}
selectPreset("classic");
updateAimLabels();refreshAimProfiles();
updateReflexSettings();
renderAll();
refreshCoach();
loadSettings();
$("authGate").style.display="grid";
(async()=>{try{const response=await fetch("/api/me",{credentials:"same-origin"});if(response.ok){const me=await response.json();await loadUserData(me.username)}}catch{}})();
