<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>预约 · 彼雅妆造</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--card:#fffdfa;
    --gold:#a8815a;--gold-d:#8c6844;
    --green:#2f5340;--red:#b4533f;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  html,body{overflow-x:hidden;}
  body{
    margin:0;background:var(--bg);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;line-height:1.6;
  }
  a{text-decoration:none;color:inherit;}
  header{
    position:sticky;top:0;z-index:20;
    background:rgba(250,247,241,.92);backdrop-filter:blur(12px);
    border-bottom:1px solid var(--line);
  }
  .nav{max-width:880px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);cursor:pointer;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .who{font-size:12.5px;color:var(--ink-3);}

  main{max-width:880px;margin:0 auto;padding:24px 24px 140px;}

  .block{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    padding:22px 24px;margin-bottom:16px;
  }
  .block h2{
    margin:0 0 4px;font-size:14px;font-weight:600;letter-spacing:2px;
    display:flex;align-items:center;gap:9px;
  }
  .block h2 .no{
    width:20px;height:20px;border-radius:50%;background:var(--ink);color:#f8f4ec;
    font-size:11px;display:inline-flex;align-items:center;justify-content:center;
    letter-spacing:0;font-weight:500;
  }
  .block .hint{margin:0 0 18px;font-size:12px;color:var(--ink-3);letter-spacing:.5px;}
  .opt{font-size:11px;color:var(--ink-3);font-weight:400;letter-spacing:0;}

  /* 档期 */
  .field{display:flex;gap:14px;flex-wrap:wrap;}
  .f-item{flex:1;min-width:200px;}
  .f-item label{display:block;font-size:12px;color:var(--ink-2);margin-bottom:7px;letter-spacing:1px;}
  input[type=date],input[type=text],select,textarea{
    width:100%;font-family:inherit;font-size:13.5px;color:var(--ink);
    padding:11px 14px;border:1px solid var(--line);border-radius:10px;
    background:#fff;outline:none;transition:.2s;
  }
  input:focus,select:focus,textarea:focus{border-color:#cdb79b;}
  textarea{resize:vertical;min-height:82px;line-height:1.7;}
  .slots{display:flex;gap:8px;flex-wrap:wrap;margin-top:9px;}
  .slot{
    font-size:12px;letter-spacing:.5px;color:var(--ink-2);
    padding:6px 13px;border-radius:999px;border:1px solid var(--line);
    background:#fff;cursor:pointer;transition:.2s;user-select:none;
  }
  .slot:hover{border-color:#d6c6b0;color:var(--ink);}
  .slot.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .slot.busy{background:#f4f1ec;color:var(--ink-2);border-color:#ddd3c4;}
  .slot.busy.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .slot i{
    font-style:normal;font-size:10.5px;line-height:1;margin-left:5px;padding:2px 6px;
    border-radius:999px;background:#e8dfd1;color:#8c7350;vertical-align:1px;
  }
  .slot.on i{background:rgba(255,255,255,.24);color:#f8f4ec;}

  /* 服装网格 */
  .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:12px;}
  .pick{
    position:relative;border:1px solid var(--line);border-radius:11px;overflow:hidden;
    background:#fff;cursor:pointer;transition:.18s;
  }
  .pick:hover{border-color:#d6c6b0;}
  .pick.on{border-color:var(--gold);box-shadow:0 0 0 1px var(--gold);}
  .pick .thumb{
    position:relative;
    width:100%;aspect-ratio:3/4;background:#f3eee6;overflow:hidden;
    display:flex;align-items:center;justify-content:center;
    color:#b9ad9c;font-size:11.5px;letter-spacing:1px;
  }
  .pick .thumb .ph{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;}
  .pick .thumb img{position:relative;z-index:1;width:100%;height:100%;object-fit:cover;display:block;}
  .pick .meta{padding:10px 12px 12px;}
  .pick .nm{font-size:13px;letter-spacing:.5px;margin-bottom:5px;
    overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
  .pick .sub{font-size:11.5px;color:var(--ink-3);letter-spacing:.3px;
    overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
  .pick .tick{
    position:absolute;top:9px;right:9px;width:20px;height:20px;border-radius:50%;
    background:var(--gold);color:#fff;font-size:12px;
    display:none;align-items:center;justify-content:center;
  }
  .pick.on .tick{display:flex;}
  .pick.off{opacity:.45;cursor:not-allowed;}
  .pick .tagoff{
    position:absolute;top:9px;left:9px;font-size:10.5px;letter-spacing:.5px;z-index:3;
    background:rgba(51,41,31,.78);color:#f8f4ec;padding:3px 8px;border-radius:999px;
  }
  .pick .tagoff.busy{background:rgba(180,83,63,.9);}

  /* 妆面行 */
  .mk{display:flex;align-items:center;gap:14px;padding:13px 0;border-bottom:1px dashed var(--line);cursor:pointer;}
  .mk:last-child{border-bottom:none;}
  .mk.off{opacity:.55;cursor:not-allowed;}
  .mk .tagoff.busy{
    font-size:10.5px;letter-spacing:.5px;margin-left:8px;padding:2px 7px;
    border-radius:999px;background:#fbeeeb;color:#b4533f;font-weight:400;
  }
  .mk .dot{
    width:17px;height:17px;border-radius:50%;border:1.5px solid #cfc3b1;flex:0 0 17px;
    transition:.2s;position:relative;
  }
  .mk.on .dot{border-color:var(--gold);}
  .mk.on .dot::after{
    content:"";position:absolute;inset:3px;border-radius:50%;background:var(--gold);
  }
  .mk .info{flex:1;min-width:0;}
  .mk .t{font-size:13.5px;letter-spacing:.5px;}
  .mk .d{font-size:11.5px;color:var(--ink-3);margin-top:2px;}
  .mk .p{font-size:14px;color:var(--gold-d);font-weight:600;white-space:nowrap;}

  .empty-inline{padding:26px 0;text-align:center;color:var(--ink-3);font-size:12.5px;letter-spacing:1px;}

  /* 底部结算 */
  .bar{
    position:fixed;left:0;right:0;bottom:0;z-index:30;
    background:rgba(255,253,250,.96);backdrop-filter:blur(14px);
    border-top:1px solid var(--line);
  }
  .bar-in{max-width:880px;margin:0 auto;padding:14px 24px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .sum{min-width:0;}
  .sum .lab{font-size:11.5px;color:var(--ink-3);letter-spacing:1px;}
  .sum .num{font-size:22px;font-weight:600;color:var(--gold-d);letter-spacing:.5px;}
  .sum .sel{font-size:11.5px;color:var(--ink-3);margin-top:2px;}
  .submit{
    font-family:inherit;font-size:13.5px;letter-spacing:2px;
    padding:13px 34px;border-radius:999px;border:none;
    background:var(--ink);color:#f8f4ec;cursor:pointer;transition:.2s;white-space:nowrap;
  }
  .submit:hover{background:#241c15;}
  .submit:disabled{opacity:.5;cursor:not-allowed;}

  .toast{
    position:fixed;left:50%;bottom:110px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;
    font-size:13px;letter-spacing:1px;padding:13px 24px;border-radius:999px;
    opacity:0;pointer-events:none;transition:.28s;z-index:99;max-width:86vw;text-align:center;
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  /* 成功浮层 */
  .mask{
    position:fixed;inset:0;background:rgba(51,41,31,.42);z-index:80;
    display:none;align-items:center;justify-content:center;padding:24px;
  }
  .mask.show{display:flex;}
  .done{
    background:var(--card);border-radius:16px;padding:34px 32px;max-width:360px;width:100%;
    text-align:center;border:1px solid var(--line);
  }
  .done .ico{
    width:52px;height:52px;border-radius:50%;margin:0 auto 18px;
    background:#eef5ef;color:var(--green);font-size:24px;
    display:flex;align-items:center;justify-content:center;
  }
  .done h3{margin:0 0 8px;font-size:16px;letter-spacing:2px;}
  .done p{margin:0 0 22px;font-size:12.5px;color:var(--ink-2);line-height:2;}
  .done .ono{font-family:ui-monospace,Menlo,Consolas,monospace;color:var(--ink);font-size:12px;}
  .done .row2{display:flex;gap:10px;}
  .done button{
    flex:1;font-family:inherit;font-size:12.5px;letter-spacing:1px;padding:11px 0;
    border-radius:999px;cursor:pointer;transition:.2s;
  }
  .done .go{background:var(--ink);color:#f8f4ec;border:none;}
  .done .again{background:#fff;color:var(--ink-2);border:1px solid var(--line);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:18px 16px 150px;}
    .block{padding:18px 16px;}
    .grid{grid-template-columns:repeat(auto-fill,minmax(140px,1fr));}
    .bar-in{padding:12px 16px;}
    .submit{padding:12px 24px;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <span class="back" onclick="location.href='/'">返回</span>
      <h1>预约</h1>
    </div>
    <span class="who" id="who"></span>
  </div>
</header>

<main>

  <div class="block">
    <h2><span class="no">1</span>选档期</h2>
    <p class="hint">预约日期不能早于今天，档期以妆造师确认为准。</p>
    <div class="field">
      <div class="f-item">
        <label>预约日期</label>
        <input type="date" id="date">
      </div>
      <div class="f-item">
        <label>预约时段</label>
        <input type="text" id="slot" placeholder="点下面选，或自己写" maxlength="30">
        <div class="slots" id="slots"></div>
      </div>
    </div>
  </div>

  <div class="block">
    <h2><span class="no">2</span>挑服装 <span class="opt">可多选，不选也行</span></h2>
    <p class="hint">每套按标注价格计入合计，选几套算几套。</p>
    <div class="grid" id="clothesBox"><div class="empty-inline">正在读取服装</div></div>
  </div>

  <div class="block">
    <h2><span class="no">3</span>选妆面 <span class="opt">单选，不选也行</span></h2>
    <p class="hint">下单金额＝所约妆面价＋所选服装的租用价，服装与妆面至少选一样。</p>
    <div id="mkBox"><div class="empty-inline">正在读取妆面</div></div>
  </div>

  <div class="block">
    <h2><span class="no">4</span>对角色 <span class="opt">可选</span></h2>
    <p class="hint">选一份角色档案，妆造师会提前按围度和风格备料。</p>
    <select id="avatar"><option value="">不指定角色</option></select>
  </div>

  <div class="block">
    <h2><span class="no">5</span>留句话 <span class="opt">可选</span></h2>
    <p class="hint">想要的效果、避雷点、到店时间，都可以写在这里，最多 500 字。</p>
    <textarea id="remark" maxlength="500" placeholder="例如：想要偏冷调的复原妆，眼妆不要太浓；下午三点到店。"></textarea>
  </div>

</main>

<div class="bar">
  <div class="bar-in">
    <div class="sum">
      <div class="lab">合计</div>
      <div class="num"><span id="amount">0</span> 元</div>
      <div class="sel" id="selInfo">还没选内容</div>
    </div>
    <button class="submit" id="btnSubmit">提交预约</button>
  </div>
</div>

<div class="toast" id="toast"></div>

<div class="mask" id="mask">
  <div class="done">
    <div class="ico">✓</div>
    <h3>预约提交成功</h3>
    <p>订单已送到妆造师那边，审核结果会在「我的订单」里更新。<br>
       订单号 <span class="ono" id="doneNo"></span></p>
    <div class="row2">
      <button class="again" onclick="location.reload()">再约一单</button>
      <button class="go" onclick="location.href='/my.jsp'">看我的订单</button>
    </div>
  </div>
</div>

<script>
  const TOKEN_KEY = "yb_token";
  const USER_KEY = "yb_user";
  const token = localStorage.getItem(TOKEN_KEY);
  let user = null;
  try{ user = JSON.parse(localStorage.getItem(USER_KEY) || "null"); }catch(e){}

  if(!token){ location.href = "/login.jsp"; }
  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "";

  function authHeaders(){
    return { "Authorization": "Bearer " + token, "Content-Type": "application/json" };
  }

  let toastTimer = null;
  function toast(msg){
    const t = document.getElementById("toast");
    t.textContent = msg;
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.classList.remove("show"), 2400);
  }

  /* 今天，按本地时间算，不能用 toISOString 防止差一天 */
  function todayStr(){
    const d = new Date();
    const p = n => String(n).padStart(2, "0");
    return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate());
  }
  const dateEl = document.getElementById("date");
  dateEl.min = todayStr();
  dateEl.value = todayStr();

  /* 时段快捷 + 档期占用 */
  const SLOTS = ["09:00-11:00", "11:00-13:00", "13:00-15:00", "15:00-17:00", "18:00-20:00"];
  const slotEl = document.getElementById("slot");
  const slotsBox = document.getElementById("slots");

  let busyMap = {};

  function busyOf(slot){
    return busyMap[slot] || null;
  }
  function takenClothes(){
    const b = busyOf(slotEl.value.trim());
    return b ? (b.clothesIds || []) : [];
  }
  function takenMakeup(){
    const b = busyOf(slotEl.value.trim());
    return b ? (b.makeupIds || []) : [];
  }

  function paintSlots(){
    const cur = slotEl.value.trim();
    slotsBox.innerHTML = SLOTS.map(s => {
      const b = busyOf(s);
      const cls = "slot" + (s === cur ? " on" : "") + (b ? " busy" : "");
      return `<span class="${cls}" data-v="${s}">${s}${b ? `<i>${b.count}</i>` : ""}</span>`;
    }).join("");
    slotsBox.querySelectorAll(".slot").forEach(el => {
      el.onclick = () => {
        slotsBox.querySelectorAll(".slot").forEach(x => x.classList.remove("on"));
        el.classList.add("on");
        slotEl.value = el.dataset.v;
        applySlotChange();
      };
    });
  }

  async function loadSlots(){
    const d = dateEl.value;
    if(!d){ busyMap = {}; paintSlots(); return; }
    try{
      const r = await fetch("/api/order/slots?date=" + d, { headers: authHeaders() }).then(x => x.json());
      busyMap = {};
      if(r.code === 0 && r.data && Array.isArray(r.data.slots)){
        r.data.slots.forEach(s => { busyMap[s.timeSlot] = s; });
      }
    }catch(e){
      busyMap = {};
    }
    paintSlots();
  }

  /* 换了时段后，已经选上但被这个时段占着的内容要摘掉 */
  function applySlotChange(){
    const bc = takenClothes();
    const bm = takenMakeup();
    let hit = [];
    [...picked.clothes].forEach(id => {
      if(bc.includes(id)){
        picked.clothes.delete(id);
        hit.push("服装");
      }
    });
    if(picked.makeup && bm.includes(picked.makeup)){
      picked.makeup = null;
      hit.push("妆面");
    }
    if(hit.length){
      toast("这个时段有已约走的内容，帮你取消了：" + [...new Set(hit)].join("、"));
    }
    if(clothesData.length){ renderClothes(); }
    if(makeupData.length){ renderMakeup(); }
    refreshSum();
  }

  paintSlots();
  slotEl.oninput = () => {
    slotsBox.querySelectorAll(".slot").forEach(x => {
      x.classList.toggle("on", x.dataset.v === slotEl.value);
    });
    applySlotChange();
  };
  dateEl.onchange = () => {
    loadSlots();
  };

  /* 选中状态 */
  const picked = { clothes: new Set(), makeup: null };
  let clothesData = [];
  let makeupData = [];
  const catMap = {};

  function money(n){
    const v = Number(n || 0);
    return v % 1 === 0 ? String(v) : v.toFixed(2);
  }

  function refreshSum(){
    let amount = 0;
    let parts = [];
    if(picked.makeup){
      const mk = makeupData.find(m => m.id === picked.makeup);
      if(mk){ amount += Number(mk.price || 0); parts.push(mk.makeupName); }
    }
    if(picked.clothes.size){
      picked.clothes.forEach(id => {
        const c = clothesData.find(x => x.id === id);
        if(c && Number(c.price) > 0){ amount += Number(c.price); }
      });
      parts.unshift("服装 " + picked.clothes.size + " 件");
    }
    document.getElementById("amount").textContent = money(amount);
    document.getElementById("selInfo").textContent = parts.length ? parts.join(" ＋ ") : "还没选内容";
  }

  async function loadCats(){
    try{
      const [c1, c2] = await Promise.all([
        fetch("/api/clothes/category/list").then(r => r.json()),
        fetch("/api/makeup/category/list").then(r => r.json())
      ]);
      (c1.data || []).forEach(c => catMap["c" + c.id] = c.categoryName);
      (c2.data || []).forEach(c => catMap["m" + c.id] = c.categoryName);
    }catch(e){}
  }

  function renderClothes(){
    const box = document.getElementById("clothesBox");
    const busyIds = takenClothes();
    box.innerHTML = clothesData.map(c => {
      const clean = c.status === 0;
      const conflict = busyIds.includes(c.id);
      const usable = clean && !conflict;
      const cat = catMap["c" + c.categoryId] || "";
      const sub = [c.sizeInfo, c.styleTag].filter(Boolean).join(" · ") || cat;
      const img = c.coverImg
        ? `<img src="${c.coverImg}" alt="${c.clothesName}" loading="lazy" onerror="this.remove()">`
        : "";
      let offTag = "";
      if(conflict){
        offTag = `<span class="tagoff busy">这个时段已约</span>`;
      }else if(!clean){
        offTag = `<span class="tagoff">${c.status === 1 ? "清洗中" : "维修中"}</span>`;
      }
      const on = picked.clothes.has(c.id) ? " on" : "";
      const pr = Number(c.price || 0);
      return `
        <div class="pick${usable ? "" : " off"}${on}" data-id="${c.id}" data-usable="${usable}">
          <div class="thumb"><span class="ph">${cat || "暂无图"}</span>${img}</div>
          <div class="tick">✓</div>
          ${offTag}
          <div class="meta">
            <div class="nm">${c.clothesName}</div>
            <div class="sub">${sub}</div>
            <div class="sub" style="color:var(--gold,#b08d57)">${pr > 0 ? "¥" + pr + " / 套" : "价格到店问"}</div>
          </div>
        </div>`;
    }).join("");

    box.querySelectorAll(".pick").forEach(el => {
      if(el.dataset.usable !== "true") return;
      el.onclick = () => {
        const id = Number(el.dataset.id);
        if(picked.clothes.has(id)){
          picked.clothes.delete(id);
          el.classList.remove("on");
        }else{
          picked.clothes.add(id);
          el.classList.add("on");
        }
        refreshSum();
      };
    });
  }

  async function loadClothes(){
    const box = document.getElementById("clothesBox");
    try{
      const r = await fetch("/api/clothes/online").then(r => r.json());
      clothesData = (r.code === 0 && Array.isArray(r.data)) ? r.data : [];
    }catch(e){
      box.innerHTML = `<div class="empty-inline">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(!clothesData.length){
      box.innerHTML = `<div class="empty-inline">暂时没有可约的服装</div>`;
      return;
    }
    renderClothes();
  }

  function renderMakeup(){
    const box = document.getElementById("mkBox");
    const busyIds = takenMakeup();
    box.innerHTML = makeupData.map(m => {
      const conflict = busyIds.includes(m.id);
      const cat = catMap["m" + m.categoryId] || "";
      const d = [cat, m.duration ? m.duration + " 分钟" : ""].filter(Boolean).join(" · ");
      const on = picked.makeup === m.id ? " on" : "";
      return `
        <div class="mk${conflict ? " off" : ""}${on}" data-id="${m.id}" data-usable="${!conflict}">
          <span class="dot"></span>
          <div class="info">
            <div class="t">${m.makeupName}${conflict ? `<span class="tagoff busy">这个时段已约</span>` : ""}</div>
            <div class="d">${d || m.styleTag || ""}</div>
          </div>
          <div class="p">¥${money(m.price)}</div>
        </div>`;
    }).join("");

    box.querySelectorAll(".mk").forEach(el => {
      if(el.dataset.usable !== "true") return;
      el.onclick = () => {
        const id = Number(el.dataset.id);
        if(picked.makeup === id){
          picked.makeup = null;
          el.classList.remove("on");
        }else{
          picked.makeup = id;
          box.querySelectorAll(".mk").forEach(x => x.classList.remove("on"));
          el.classList.add("on");
        }
        refreshSum();
      };
    });
  }

  async function loadMakeup(){
    const box = document.getElementById("mkBox");
    try{
      const r = await fetch("/api/makeup/online").then(x => x.json());
      makeupData = (r.code === 0 && Array.isArray(r.data)) ? r.data : [];
    }catch(e){
      box.innerHTML = `<div class="empty-inline">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(!makeupData.length){
      box.innerHTML = `<div class="empty-inline">暂时没有可约的妆面</div>`;
      return;
    }
    renderMakeup();
  }

  async function loadAvatars(){
    const sel = document.getElementById("avatar");
    try{
      const r = await fetch("/api/avatar/list", { headers: authHeaders() }).then(x => x.json());
      if(r.code !== 0) return;
      (r.data || []).forEach(a => {
        const o = document.createElement("option");
        o.value = a.id;
        o.textContent = a.avatarName + (a.styleTag ? "（" + a.styleTag + "）" : "");
        sel.appendChild(o);
      });
      if(!(r.data || []).length){
        const o = document.createElement("option");
        o.value = "";
        o.textContent = "还没有角色档案，可先去建一个";
        o.disabled = true;
        sel.appendChild(o);
      }
    }catch(e){}
  }

  /* URL 预选：?clothesId=1 或 ?makeupId=2 */
  /* 带过来的日期与时段（定制单报价后小跳一步） */
  function applyQueryDate(){
    const q = new URLSearchParams(location.search);
    const d = q.get("date");
    const s = q.get("slot");
    if(d){ dateEl.value = d; }
    if(s){
      slotEl.value = s;
      slotsBox.querySelectorAll(".slot").forEach(x => x.classList.toggle("on", x.dataset.v === s));
    }
  }

  function applyQuery(){
    const q = new URLSearchParams(location.search);
    const cid = q.get("clothesId");
    const mid = q.get("makeupId");
    if(cid){
      const el = document.querySelector(`.pick[data-id="${cid}"][data-usable="true"]`);
      if(el){ el.click(); }
    }
    if(mid){
      const el = document.querySelector(`.mk[data-id="${mid}"]`);
      if(el){ el.click(); }
    }
  }

  document.getElementById("btnSubmit").onclick = async () => {
    const d = dateEl.value;
    const slot = slotEl.value.trim();
    if(!d){ toast("先选个日期"); return; }
    if(d < todayStr()){ toast("预约日期不能选今天以前的"); return; }
    if(!slot){ toast("先选个时段"); return; }
    if(!picked.clothes.size && !picked.makeup){
      toast("至少选一件服装或者一个妆面");
      return;
    }

    const btn = document.getElementById("btnSubmit");
    btn.disabled = true;
    btn.textContent = "提交中";
    try{
      const body = {
        orderDate: d,
        timeSlot: slot,
        avatarId: document.getElementById("avatar").value || null,
        makeupId: picked.makeup,
        clothesIds: Array.from(picked.clothes),
        remark: document.getElementById("remark").value.trim()
      };
      const res = await fetch("/api/order", {
        method: "POST",
        headers: authHeaders(),
        body: JSON.stringify(body)
      });
      const data = await res.json().catch(() => ({}));
      if(res.status === 401){
        localStorage.removeItem(TOKEN_KEY);
        toast("登录过期了，重新登一下");
        setTimeout(() => location.href = "/login.jsp", 900);
        return;
      }
      if(data.code !== 0){
        toast(data.msg || "提交失败");
        return;
      }
      document.getElementById("doneNo").textContent = (data.data && data.data.orderNo) || "";
      document.getElementById("mask").classList.add("show");
    }catch(e){
      toast("连不上后端");
    }finally{
      btn.disabled = false;
      btn.textContent = "提交预约";
    }
  };

  (async function init(){
    await loadCats();
    applyQueryDate();
    await loadSlots();
    await Promise.all([loadClothes(), loadMakeup(), loadAvatars()]);
    applyQuery();
    applySlotChange();
    refreshSum();
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
