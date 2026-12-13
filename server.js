"use strict";
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const crypto = require("node:crypto");
const Database = require("better-sqlite3");

const ROOT = __dirname;
const DATA_DIR = path.join(ROOT, "data");
fs.mkdirSync(DATA_DIR, { recursive: true });

function loadEnv() {
  const file = path.join(ROOT, ".env");
  if (!fs.existsSync(file)) return;
  for (const line of fs.readFileSync(file, "utf8").split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/);
    if (m && !Object.prototype.hasOwnProperty.call(process.env, m[1])) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
}
loadEnv();

const IS_PRODUCTION = process.env.NODE_ENV === "production";
const HOST = process.env.HOST || (IS_PRODUCTION ? "0.0.0.0" : "127.0.0.1");
const PORT = Number(process.env.PORT || 3000);
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || "";
if (!Number.isInteger(PORT) || PORT < 1 || PORT > 65535) throw new Error("PORT geçersiz.");
if (!["127.0.0.1", "::1", "localhost", "0.0.0.0"].includes(HOST)) throw new Error("HOST geçersiz.");
if (ADMIN_PASSWORD.length < 16 || ADMIN_PASSWORD.includes("CHANGE-THIS")) throw new Error(".env dosyasında en az 16 karakterlik güçlü bir ADMIN_PASSWORD belirleyin.");

const db = new Database(path.join(DATA_DIR, "keyflow.sqlite"));
db.pragma("journal_mode = WAL");
db.pragma("foreign_keys = ON");
db.pragma("secure_delete = ON");
db.exec(\`
CREATE TABLE IF NOT EXISTS users (
 id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT NOT NULL, username_key TEXT NOT NULL UNIQUE,
 salt TEXT NOT NULL, password_hash TEXT NOT NULL, created_at TEXT NOT NULL, last_login TEXT,
 ban_until INTEGER, ban_permanent INTEGER NOT NULL DEFAULT 0, multi_accounts TEXT NOT NULL DEFAULT '[]'
);
CREATE TABLE IF NOT EXISTS user_data (
 user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE, data_json TEXT NOT NULL DEFAULT '{}', updated_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS sessions (
 token_hash TEXT PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE, expires_at INTEGER NOT NULL, created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_sessions_expiry ON sessions(expires_at);
CREATE TABLE IF NOT EXISTS admin_sessions(token_hash TEXT PRIMARY KEY, expires_at INTEGER NOT NULL);
\`);
const q = {
 user: db.prepare("SELECT * FROM users WHERE username_key=?"),
 insert: db.prepare("INSERT INTO users(username,username_key,salt,password_hash,created_at) VALUES(?,?,?,?,?)"),
 login: db.prepare("UPDATE users SET last_login=? WHERE id=?"),
 createData: db.prepare("INSERT OR IGNORE INTO user_data(user_id,data_json,updated_at) VALUES(?,'{}',?)"),
 getData: db.prepare("SELECT data_json FROM user_data WHERE user_id=?"),
 saveData: db.prepare("INSERT INTO user_data(user_id,data_json,updated_at) VALUES(?,?,?) ON CONFLICT(user_id) DO UPDATE SET data_json=excluded.data_json,updated_at=excluded.updated_at"),
 addSession: db.prepare("INSERT INTO sessions(token_hash,user_id,expires_at,created_at) VALUES(?,?,?,?)"),
 session: db.prepare("SELECT s.user_id,s.expires_at,u.username,u.ban_until,u.ban_permanent FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.token_hash=?"),
 delSession: db.prepare("DELETE FROM sessions WHERE token_hash=?"),
 users: db.prepare("SELECT u.id,u.username,u.created_at,u.last_login,u.ban_until,u.ban_permanent,u.multi_accounts,d.data_json FROM users u LEFT JOIN user_data d ON d.user_id=u.id ORDER BY u.created_at DESC"),
 deleteUser: db.prepare("DELETE FROM users WHERE id=?"),
 ban: db.prepare("UPDATE users SET ban_until=?,ban_permanent=? WHERE id=?"),\n rename: db.prepare("UPDATE users SET username=?,username_key=? WHERE id=?"),
 multi: db.prepare("UPDATE users SET multi_accounts=? WHERE id=?")
};
const scrypt = (p,s) => new Promise((resolve,reject)=>crypto.scrypt(p,s,64,{N:1<<15,r:8,p:1,maxmem:64*1024*1024},(e,k)=>e?reject(e):resolve(k.toString("hex"))));
const hash = x => crypto.createHash("sha256").update(x).digest("hex");
const equal = (a,b) => { const x=Buffer.from(String(a)), y=Buffer.from(String(b)); return x.length===y.length && crypto.timingSafeEqual(x,y); };
const limits = new Map();
function allowed(req, name, max=8) {
 const now=Date.now(), key=name+":"+(req.socket.remoteAddress||"local"); let v=limits.get(key);
 if(!v||now-v.start>900000)v={start:now,count:0}; v.count++; limits.set(key,v);
 if(limits.size>2000)for(const [k,x] of limits)if(now-x.start>900000)limits.delete(k);
 return v.count<=max;
}
function send(res,status,obj,extra={}) {
 res.writeHead(status,{"Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store","X-Content-Type-Options":"nosniff","X-Frame-Options":"DENY","Referrer-Policy":"no-referrer","Permissions-Policy":"camera=(), microphone=(), geolocation=()",...extra});
 res.end(JSON.stringify(obj));
}
function body(req,limit=16384) { return new Promise((resolve,reject)=>{let s="";req.on("data",c=>{s+=c;if(s.length>limit){reject(Error("İstek çok büyük"));req.destroy();}});req.on("end",()=>{try{resolve(s?JSON.parse(s):{});}catch{reject(Error("Geçersiz JSON"));}});req.on("error",reject);});}
function getCookie(req,n){const p=(req.headers.cookie||"").split(";").map(x=>x.trim()).find(x=>x.startsWith(n+"="));return p?decodeURIComponent(p.slice(n.length+1)):"";}
function setCookie(res,n,t,age){res.setHeader("Set-Cookie",n+"="+t+"; HttpOnly; SameSite=Strict; Path=/; Max-Age="+age+(IS_PRODUCTION?"; Secure":""));}
function originOK(req){
 const o=req.headers.origin;
 if(!o)return true;
 const proto=String(req.headers["x-forwarded-proto"]|| (IS_PRODUCTION?"https":"http")).split(",")[0].trim();
 const host=String(req.headers["x-forwarded-host"]||req.headers.host||"").split(",")[0].trim();
 return !!host && o===proto+"://"+host;
}
function userSession(req){const t=getCookie(req,"kf_session");if(!/^[a-f0-9]{64}$/.test(t))return null;const u=q.session.get(hash(t));if(!u||u.expires_at<Date.now())return null;if(u.ban_permanent||(u.ban_until&&u.ban_until>Date.now()))return null;return u;}
function adminOK(req){const t=getCookie(req,"kf_admin");if(!/^[a-f0-9]{64}$/.test(t))return false;const a=db.prepare("SELECT expires_at FROM admin_sessions WHERE token_hash=?").get(hash(t));return !!a&&a.expires_at>Date.now();}
function startSession(res,id){const t=crypto.randomBytes(32).toString("hex"),now=Date.now();q.addSession.run(hash(t),id,now+604800000,now);setCookie(res,"kf_session",t,604800);}
function startAdmin(res){const t=crypto.randomBytes(32).toString("hex");db.prepare("INSERT INTO admin_sessions(token_hash,expires_at) VALUES(?,?)").run(hash(t),Date.now()+3600000);setCookie(res,"kf_admin",t,3600);}
async function route(req,res){
 const u=new URL(req.url,"http://"+HOST+":"+PORT), p=u.pathname;
 if(p.startsWith("/api/")&&!originOK(req))return send(res,403,{error:"Origin reddedildi."});
 if(req.method==="GET"&&p==="/api/health")return send(res,200,{ok:true,database:"sqlite-local"});
 if(req.method==="POST"&&p==="/api/register"){
  if(!allowed(req,"register",5))return send(res,429,{error:"Çok fazla kayıt denemesi."});
  const b=await body(req),name=String(b.username||"").trim(),pass=String(b.password||"");
  if(!/^[a-zA-Z0-9_]{3,20}$/.test(name)||pass.length<10||pass.length>128)return send(res,400,{error:"Kullanıcı adı 3-20, şifre 10-128 karakter olmalı."});
  if(q.user.get(name.toLowerCase()))return send(res,409,{error:"Bu kullanıcı adı alınmış."});
  const salt=crypto.randomBytes(16).toString("hex"),ph=await scrypt(pass,salt),r=q.insert.run(name,name.toLowerCase(),salt,ph,new Date().toISOString());
  q.createData.run(r.lastInsertRowid,new Date().toISOString());startSession(res,r.lastInsertRowid);return send(res,201,{ok:true,username:name});
 }
 if(req.method==="POST"&&p==="/api/login"){
  if(!allowed(req,"login",8))return send(res,429,{error:"Çok fazla giriş denemesi. 15 dakika bekle."});
  const b=await body(req),name=String(b.username||"").trim().toLowerCase(),pass=String(b.password||"");
  if(name.length>20||pass.length>128)return send(res,400,{error:"Geçersiz giriş bilgileri."});
  const a=q.user.get(name);if(!a){await scrypt(pass||"invalid-password","00000000000000000000000000000000");return send(res,401,{error:"Kullanıcı adı veya şifre hatalı."});}
  if(!equal(await scrypt(pass,a.salt),a.password_hash))return send(res,401,{error:"Kullanıcı adı veya şifre hatalı."});
  if(a.ban_permanent||(a.ban_until&&a.ban_until>Date.now()))return send(res,403,{error:"Bu hesap yasaklandı."});
  q.login.run(new Date().toISOString(),a.id);startSession(res,a.id);return send(res,200,{ok:true,username:a.username});
 }
 if(req.method==="POST"&&p==="/api/logout"){const t=getCookie(req,"kf_session");if(/^[a-f0-9]{64}$/.test(t))q.delSession.run(hash(t));setCookie(res,"kf_session","",0);return send(res,200,{ok:true});}
 if(req.method==="GET"&&p==="/api/me"){const a=userSession(req);if(!a)return send(res,401,{error:"Oturum bulunamadı."});const d=q.getData.get(a.user_id);return send(res,200,{username:a.username,data:d?JSON.parse(d.data_json):{}});}
 if(req.method==="PUT"&&p==="/api/me/data"){const a=userSession(req);if(!a)return send(res,401,{error:"Oturum bulunamadı."});const b=await body(req,2100000),json=JSON.stringify(b.data??{});if(json.length>2000000)return send(res,413,{error:"Veri çok büyük."});q.saveData.run(a.user_id,json,new Date().toISOString());return send(res,200,{ok:true});}
 if(req.method==="POST"&&p==="/api/admin/login"){if(!allowed(req,"admin",5))return send(res,429,{error:"Yönetici giriş sınırı aşıldı."});const b=await body(req);if(!equal(String(b.password||""),ADMIN_PASSWORD))return send(res,401,{error:"Yönetici şifresi yanlış."});startAdmin(res);return send(res,200,{ok:true});}
 if(req.method==="POST"&&p==="/api/admin/logout"){const t=getCookie(req,"kf_admin");if(/^[a-f0-9]{64}$/.test(t))db.prepare("DELETE FROM admin_sessions WHERE token_hash=?").run(hash(t));setCookie(res,"kf_admin","",0);return send(res,200,{ok:true});}
 if(p.startsWith("/api/admin/")){
  if(!adminOK(req))return send(res,401,{error:"Yönetici oturumu gerekli."});
  if(req.method==="GET"&&p==="/api/admin/users")return send(res,200,{users:q.users.all().map(x=>{let d={};try{d=JSON.parse(x.data_json||"{}")}catch{}return {id:x.id,username:x.username,created_at:x.created_at,last_login:x.last_login,ban_until:x.ban_until,ban_permanent:!!x.ban_permanent,multi_accounts:JSON.parse(x.multi_accounts),sessions:Array.isArray(d.sessions)?d.sessions.length:0,xp:Number(d.xp)||0}})});
  if(req.method==="DELETE"&&/^\/api\/admin\/users\/\d+$/.test(p)){q.deleteUser.run(Number(p.split("/").pop()));return send(res,200,{ok:true});}
  if(req.method==="POST"&&p==="/api/admin/unban"){const b=await body(req),id=Number(b.id);if(!Number.isSafeInteger(id)||id<1)return send(res,400,{error:"Geçersiz kullanıcı."});q.ban.run(null,0,id);return send(res,200,{ok:true});}
  if(req.method==="PATCH"&&p==="/api/admin/rename"){const b=await body(req),id=Number(b.id),name=String(b.username||"").trim();if(!Number.isSafeInteger(id)||id<1||!/^[a-zA-Z0-9_]{3,20}$/.test(name))return send(res,400,{error:"Kullanıcı adı geçersiz."});if(q.user.get(name.toLowerCase()))return send(res,409,{error:"Bu kullanıcı adı alınmış."});q.rename.run(name,name.toLowerCase(),id);return send(res,200,{ok:true});}
  if(req.method==="PATCH"&&p==="/api/admin/multi"){const b=await body(req),id=Number(b.id),other=Number(b.otherId);if(!Number.isSafeInteger(id)||!Number.isSafeInteger(other)||id===other)return send(res,400,{error:"Geçersiz hesap seçimi."});const a=db.prepare("SELECT multi_accounts FROM users WHERE id=?").get(id),o=db.prepare("SELECT multi_accounts FROM users WHERE id=?").get(other);if(!a||!o)return send(res,404,{error:"Hesap bulunamadı."});let aa=JSON.parse(a.multi_accounts),oo=JSON.parse(o.multi_accounts);if(b.link===true){if(!aa.includes(other))aa.push(other);if(!oo.includes(id))oo.push(id)}else{aa=aa.filter(x=>x!==other);oo=oo.filter(x=>x!==id)}q.multi.run(JSON.stringify(aa),id);q.multi.run(JSON.stringify(oo),other);return send(res,200,{ok:true});}
  if(req.method==="POST"&&p==="/api/admin/ban"){const b=await body(req),id=Number(b.id),perm=b.permanent===true,until=perm?null:Date.now()+Math.min(Math.max(Number(b.durationMs)||0,0),2592000000);if(!Number.isSafeInteger(id)||id<1||(!perm&&until<=Date.now()))return send(res,400,{error:"Geçersiz ban süresi."});q.ban.run(until,perm?1:0,id);return send(res,200,{ok:true});}
 }
 if(req.method==="GET"&&p==="/"){res.writeHead(200,{"Content-Type":"text/html; charset=utf-8","X-Content-Type-Options":"nosniff","X-Frame-Options":"DENY","Referrer-Policy":"no-referrer"});return fs.createReadStream(path.join(ROOT,"index.html")).pipe(res);}
 return send(res,404,{error:"Bulunamadı."});
}
const server=http.createServer((req,res)=>route(req,res).catch(e=>{console.error("İstek hatası:",e.message);if(!res.headersSent)send(res,500,{error:"Sunucu hatası."});else res.destroy();}));
server.listen(PORT,HOST,()=>{console.log("KEYFLOW COACH: http://"+HOST+":"+PORT);console.log("SQLite DB: "+path.join(DATA_DIR,"keyflow.sqlite"));console.log("Yalnızca bu bilgisayardan erişilebilir.");});
process.on("SIGINT",()=>{db.close();server.close(()=>process.exit(0));});
