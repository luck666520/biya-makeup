<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>全部服装与妆面 · 彼雅妆造</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--card:#fffdfa;
    --gold:#a8815a;--gold-d:#8c6844;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  html,body{overflow-x:hidden;}
  body{
    margin:0;background:var(--bg);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;line-height:1.6;
  }
  header{
    position:sticky;top:0;z-index:20;
    background:rgba(250,247,241,.92);backdrop-filter:blur(12px);
    border-bottom:1px solid var(--line);
  }
  .nav{max-width:1180px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);cursor:pointer;text-decoration:none;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .right{display:flex;align-items:center;gap:14px;font-size:12.5px;}
  .nav .right a{color:var(--ink-2);text-decoration:none;}
  .nav .who{color:var(--ink-3);}

  main{max-width:1180px;margin:0 auto;padding:24px 24px 80px;}

  .kinds{display:flex;gap:10px;margin-bottom:18px;align-items:center;}
  .count{margin-left:auto;font-size:12px;color:var(--ink-3);letter-spacing:1px;}
  .search{position:relative;margin-left:18px;}
  .search input{
    width:220px;height:34px;padding:0 30px 0 16px;border-radius:17px;
    border:1px solid var(--line);background:#fff;font-size:13px;color:var(--ink);
    outline:none;transition:border-color .18s,box-shadow .18s;
  }
  .search input::placeholder{color:#b6a999;}
  .search input:focus{border-color:var(--gold);box-shadow:0 0 0 3px rgba(176,141,87,.10);}
  .search .ico{position:absolute;left:11px;top:50%;transform:translateY(-50%);font-size:13px;color:#b6a999;pointer-events:none;}
  .search .clr{
    position:absolute;right:8px;top:50%;transform:translateY(-50%);
    width:18px;height:18px;border:none;border-radius:50%;background:#e9e2d8;color:#7d7062;
    font-size:11px;line-height:1;cursor:pointer;display:none;
  }
  .search.has .clr{display:block;}
  .kind{
    font-size:14px;letter-spacing:2px;padding:10px 28px;border-radius:11px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);cursor:pointer;
    transition:.2s;user-select:none;
  }
  .kind.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}

  .cats{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:22px;padding-bottom:16px;border-bottom:1px solid var(--line);}
  .cat{
    font-size:12.5px;letter-spacing:1px;padding:7px 15px;border-radius:999px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;user-select:none;
  }
  .cat.on{background:#f4efe6;border-color:#dccdb8;color:var(--ink);}

  .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:20px;}
  .card{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    overflow:hidden;cursor:pointer;transition:.22s;display:flex;flex-direction:column;
  }
  .card:hover{transform:translateY(-3px);border-color:#dccdb8;box-shadow:0 20px 36px -30px rgba(51,41,31,.8);}
  .card.off{opacity:.72;}
  .thumb{
    position:relative;width:100%;aspect-ratio:3/4;overflow:hidden;
    background:radial-gradient(circle at 50% 40%,#fdf9f3 0%,#f3e9da 58%,#eadfcc 100%);
  }
  .thumb img{width:100%;height:100%;object-fit:cover;display:block;position:relative;z-index:1;transition:.3s;}
  .card.is-mk .thumb{aspect-ratio:1/1;}
  .card.is-mk .thumb img{object-position:center 35%;}
  .card:hover .thumb img{transform:scale(1.03);}
  .thumb .ph{
    position:absolute;inset:0;display:flex;align-items:center;justify-content:center;
    font-size:12px;letter-spacing:2px;color:#a08c76;text-align:center;padding:10px;
  }
  .thumb .ct{
    position:absolute;top:10px;left:10px;z-index:2;font-size:11px;letter-spacing:.5px;
    background:rgba(255,253,250,.9);color:#6f6355;padding:3px 9px;border-radius:999px;
  }
  .thumb .st{
    position:absolute;top:10px;right:10px;z-index:2;font-size:11px;letter-spacing:.5px;
    padding:3px 9px;border-radius:999px;
  }
  .st.warn{background:rgba(180,83,63,.9);color:#fff;}
  .info{padding:14px 16px 16px;display:flex;flex-direction:column;gap:6px;flex:1;}
  .info h3{margin:0;font-size:15.5px;font-weight:600;letter-spacing:.5px;}
  .info .sub{font-size:12.5px;color:var(--ink-3);letter-spacing:.5px;}
  .info .foot{display:flex;align-items:baseline;justify-content:space-between;margin-top:auto;padding-top:10px;border-top:1px dashed var(--line);}
  .info .price{font-size:17px;font-weight:600;color:var(--gold-d);}
  .info .price.dim{font-size:12.5px;font-weight:400;color:var(--ink-3);letter-spacing:.5px;}
  .info .go{font-size:12.5px;color:var(--gold);letter-spacing:1px;}

  .empty{
    grid-column:1/-1;padding:80px 20px;text-align:center;
    border:1px dashed var(--line);border-radius:14px;
    color:var(--ink-3);font-size:13px;letter-spacing:1px;background:rgba(255,255,255,.5);
  }

  /* 详情弹窗 */
  .mask{position:fixed;inset:0;background:rgba(41,32,23,.46);z-index:60;
    display:flex;align-items:center;justify-content:center;padding:28px;
    opacity:0;pointer-events:none;transition:.26s;backdrop-filter:blur(3px);}
  .mask.show{opacity:1;pointer-events:auto;}
  .dialog{position:relative;width:100%;max-width:880px;max-height:90vh;overflow:auto;
    background:var(--card);border-radius:18px;padding:30px 32px;
    box-shadow:var(--shadow-l);transform:translateY(16px);transition:.26s;}
  .mask.show .dialog{transform:none;}
  .dialog .x{position:absolute;top:16px;right:20px;font-size:24px;line-height:1;
    color:var(--ink-3);cursor:pointer;user-select:none;}
  .dialog .x:hover{color:var(--ink);}
  .dgrid{display:grid;grid-template-columns:1fr 1fr;gap:30px;}
  .dmain{width:100%;aspect-ratio:4/5;border-radius:12px;overflow:hidden;
    background:radial-gradient(circle at 50% 40%,#fdf9f3 0%,#f3e9da 58%,#eadfcc 100%);}
  .dmain img{width:100%;height:100%;object-fit:cover;display:block;}
  .dthumbs{display:flex;gap:8px;margin-top:10px;flex-wrap:wrap;}
  .dthumbs i{display:block;width:54px;height:70px;border-radius:7px;overflow:hidden;
    border:1px solid var(--line);cursor:pointer;transition:.2s;background:#f3eee6;}
  .dthumbs i.on{border-color:var(--gold);box-shadow:0 0 0 1px var(--gold);}
  .dthumbs img{width:100%;height:100%;object-fit:cover;display:block;}
  .dinfo{padding-top:6px;display:flex;flex-direction:column;gap:12px;}
  .dinfo .dct{font-size:11.5px;letter-spacing:2px;color:var(--gold);}
  .dinfo h2{margin:0;font-size:23px;letter-spacing:2px;line-height:1.4;}
  .dinfo .dsub{font-size:12.5px;color:var(--ink-3);letter-spacing:.5px;
    padding-bottom:14px;border-bottom:1px solid var(--line);}
  .dinfo .ddesc{margin:0;font-size:13.5px;color:var(--ink-2);line-height:1.95;white-space:pre-wrap;}
  .dinfo .dprice{font-size:26px;font-weight:600;color:var(--gold-d);letter-spacing:1px;
    margin-top:6px;padding-top:16px;border-top:1px solid var(--line);}
  .dinfo .dprice small{font-size:12.5px;font-weight:400;color:var(--ink-3);margin-left:8px;letter-spacing:1px;}
  .dinfo .btn{font:inherit;font-size:14px;letter-spacing:3px;padding:14px 28px;border-radius:11px;
    border:1px solid var(--ink);background:var(--ink);color:#f8f4ec;cursor:pointer;transition:.22s;}
  .dinfo .btn:hover{background:#4a3d31;border-color:#4a3d31;}
  .dinfo .btn:disabled{background:#f1ece4;color:var(--ink-3);border-color:var(--line);cursor:not-allowed;}
  .dinfo .dtip{font-size:11.5px;color:var(--ink-3);letter-spacing:.5px;line-height:1.7;}

  @media (max-width:760px){
    .dgrid{grid-template-columns:1fr;gap:18px;}
    .dialog{padding:22px 18px;max-height:94vh;}
    .dinfo h2{font-size:19px;}
  }

  .toast{
    position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;font-size:13px;letter-spacing:1px;
    padding:13px 24px;border-radius:999px;opacity:0;pointer-events:none;
    transition:.28s;z-index:99;max-width:86vw;text-align:center;
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:18px 16px 60px;}
    .grid{grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:12px;}
    .kind{padding:9px 18px;font-size:13px;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <a class="back" href="/">返回首页</a>
      <h1 id="title">全部服装</h1>
    </div>
    <div class="right">
      <a href="/custom.jsp">定制需求</a>
      <a href="/wish.jsp">心愿墙</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="kinds">
    <div class="kind on" data-kind="clothes">服装</div>
    <div class="kind" data-kind="makeup">妆面套餐</div>
    <div class="search" id="search">
      <input id="kw" type="search" placeholder="搜名称或风格" autocomplete="off">
      <button class="clr" id="kwClr" type="button" title="清空">×</button>
    </div>
    <span class="count" id="count"></span>
  </div>
  <div class="cats" id="cats"></div>
  <div class="grid" id="grid"></div>
</main>

<div class="mask" id="maskD">
  <div class="dialog">
    <span class="x" data-close>×</span>
    <div class="dgrid">
      <div>
        <div class="dmain"><img id="dImg" alt=""></div>
        <div class="dthumbs" id="dThumbs"></div>
      </div>
      <div class="dinfo">
        <div class="dct" id="dCat"></div>
        <h2 id="dName"></h2>
        <div class="dsub" id="dSub"></div>
        <p class="ddesc" id="dDesc"></p>
        <div class="dprice" id="dPrice"></div>
        <button class="btn" id="dGo">去预约</button>
        <div class="dtip" id="dTip"></div>
      </div>
    </div>
  </div>
</div>

<div class="toast" id="toast"></div>

<script>
  const token = localStorage.getItem("yb_token");
  let user = null;
  try{ user = JSON.parse(localStorage.getItem("yb_user") || "null"); }catch(e){}
  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "未登录";

  let kind = "clothes";
  let catId = "";
  let cats = [];
  let items = [];
  let kw = "";

  let toastTimer = null;
  function toast(msg){
    const t = document.getElementById("toast");
    t.textContent = msg;
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.classList.remove("show"), 2200);
  }
  function authHeaders(){
    return { "Authorization": "Bearer " + token, "Content-Type": "application/json" };
  }
  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
  }

  async function loadCats(){
    const url = kind === "clothes" ? "/api/clothes/category/list" : "/api/makeup/category/list";
    try{
      const r = await fetch(url).then(x => x.json());
      cats = (r.code === 0 ? r.data : []) || [];
    }catch(e){ cats = []; }
    paintCats();
  }

  function paintCats(){
    const el = document.getElementById("cats");
    el.innerHTML = `<span class="cat${catId === "" ? " on" : ""}" data-c="">全部</span>` +
      cats.map(c => `<span class="cat${String(catId) === String(c.id) ? " on" : ""}" data-c="${c.id}">${esc(c.categoryName)}</span>`).join("");
    el.querySelectorAll(".cat").forEach(x => {
      x.onclick = () => { catId = x.dataset.c; paintCats(); loadItems(); };
    });
  }

  function catName(id){
    const c = cats.find(x => x.id === id);
    return c ? c.categoryName : "";
  }

  async function loadItems(){
    const grid = document.getElementById("grid");
    grid.innerHTML = `<div class="empty">正在读取</div>`;
    const base = kind === "clothes" ? "/api/clothes/online" : "/api/makeup/online";
    const url = base + (catId === "" ? "" : ("?categoryId=" + catId));
    try{
      const r = await fetch(url).then(x => x.json());
      const all = (r.code === 0 ? r.data : []) || [];
      const k = kw.trim().toLowerCase();
      items = k
        ? all.filter(o => ((o.clothesName || o.makeupName || "") + " " + (o.styleTag || "") + " " + (o.description || "")).toLowerCase().indexOf(k) >= 0)
        : all;
    }catch(e){
      grid.innerHTML = `<div class="empty">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(!items.length){
      document.getElementById("count").textContent = "";
      grid.innerHTML = kw.trim()
        ? `<div class="empty">没搜到「${esc(kw.trim())}」，换个词试试</div>`
        : `<div class="empty">这个分类下暂时没有可约的${kind === "clothes" ? "服装" : "妆面"}</div>`;
      return;
    }
    document.getElementById("count").textContent = "共 " + items.length + (kind === "clothes" ? " 件" : " 套");
    grid.innerHTML = items.map((o, i) => render(o, i)).join("");
    grid.querySelectorAll(".card").forEach(el => {
      el.onclick = () => openDetail(Number(el.dataset.idx));
    });
  }

  /* 详情 */
  let curIdx = -1;

  function openDetail(i){
    const o = items[i];
    if(!o) return;
    curIdx = i;
    const isClothes = kind === "clothes";
    const name = isClothes ? o.clothesName : o.makeupName;
    const usable = isClothes ? (o.status === 0) : true;

    document.getElementById("dCat").textContent = catName(o.categoryId) || (isClothes ? "服装" : "妆面");
    document.getElementById("dName").textContent = name;
    document.getElementById("dSub").textContent = isClothes
      ? ["尺码 " + (o.sizeInfo || "到店量体"), o.styleTag || ""].filter(Boolean).join("　·　")
      : [(o.duration || 0) + " 分钟", o.styleTag || ""].filter(Boolean).join("　·　");
    document.getElementById("dDesc").textContent = o.description
      || (isClothes ? "具体版型与上身效果可以到店看实物，妆造师会按你的角色档案配发型与配饰。" : "妆面含妆造设计与到店上妆，可按角色档案调整浓淡。");
    const cprice = isClothes ? Number(o.price || 0) : 0;
    document.getElementById("dPrice").innerHTML = isClothes
      ? (cprice > 0
          ? `¥${cprice.toFixed(0)}<small>一套一档期，妆面另算</small>`
          : `价格到店问<small>这套还没标价，先和店里确认</small>`)
      : `¥${Number(o.price || 0).toFixed(0)}<small>含妆造与上妆</small>`;

    const go = document.getElementById("dGo");
    go.disabled = !usable;
    go.textContent = usable ? "去预约" : (o.status === 1 ? "清洗中，暂不可约" : "维修中，暂不可约");
    go.onclick = () => {
      if(!usable) return;
      if(!token){
        toast("先登录再预约");
        setTimeout(() => location.href = "/login.jsp", 800);
        return;
      }
      location.href = "/booking.jsp" + (isClothes ? "?clothesId=" + o.id : "?makeupId=" + o.id);
    };
    document.getElementById("dTip").textContent = isClothes
      ? "预约时还要选日期和时段，被占的时段会标出来。"
      : "同一天可以只约妆面，服装到店再挑。";

    /* 图集：封面 + imgList */
    const pics = [];
    if(o.coverImg) pics.push(o.coverImg);
    if(o.imgList) String(o.imgList).split(",").map(s => s.trim()).filter(Boolean).forEach(s => {
      if(!pics.includes(s)) pics.push(s);
    });
    const main = document.getElementById("dImg");
    const thumbs = document.getElementById("dThumbs");
    if(!pics.length){
      main.removeAttribute("src");
      thumbs.innerHTML = "";
    }else{
      main.src = pics[0];
      thumbs.innerHTML = pics.length > 1
        ? pics.map((p, k) => `<i class="${k === 0 ? "on" : ""}" data-p="${esc(p)}"><img src="${esc(p)}" alt=""></i>`).join("")
        : "";
      thumbs.querySelectorAll("i").forEach(t => {
        t.onclick = () => {
          main.src = t.dataset.p;
          thumbs.querySelectorAll("i").forEach(x => x.classList.remove("on"));
          t.classList.add("on");
        };
      });
    }
    document.getElementById("maskD").classList.add("show");
  }

  function render(o, i){
    const isClothes = kind === "clothes";
    const name = isClothes ? o.clothesName : o.makeupName;
    const usable = isClothes ? (o.status === 0) : true;
    const cat = catName(o.categoryId);
    const sub = isClothes
      ? [o.sizeInfo ? "尺码 " + o.sizeInfo : "", o.styleTag || ""].filter(Boolean).join(" · ")
      : [(o.duration || 0) + " 分钟", o.styleTag || ""].filter(Boolean).join(" · ");
    const cprice = isClothes ? Number(o.price || 0) : 0;
    const foot = isClothes
      ? (cprice > 0
          ? `<span class="price">¥${cprice.toFixed(0)}<small>一套</small></span><span class="go">看细节</span>`
          : `<span class="price dim">价格到店问</span><span class="go">看细节</span>`)
      : `<span class="price">¥${Number(o.price || 0).toFixed(0)}</span><span class="go">看细节</span>`;
    let st = "";
    if(isClothes && !usable){
      st = `<span class="st warn">${o.status === 1 ? "清洗中" : "维修中"}</span>`;
    }
    return `
      <div class="card${usable ? "" : " off"}${isClothes ? "" : " is-mk"}" data-id="${o.id}" data-idx="${i}" data-ok="${usable ? 1 : 0}">
        <div class="thumb">
          <span class="ph">${esc(cat || "暂无图")}</span>
          ${o.coverImg ? `<img src="${esc(o.coverImg)}" alt="${esc(name)}" loading="lazy" onerror="this.remove()">` : ""}
          <span class="ct">${esc(cat)}</span>
          ${st}
        </div>
        <div class="info">
          <h3>${esc(name)}</h3>
          <div class="sub">${esc(sub || "—")}</div>
          <div class="foot">${foot}</div>
        </div>
      </div>`;
  }

  document.querySelectorAll("[data-close]").forEach(el => {
    el.onclick = () => el.closest(".mask").classList.remove("show");
  });
  document.querySelectorAll(".mask").forEach(m => {
    m.onclick = e => { if(e.target === m) m.classList.remove("show"); };
  });
  document.addEventListener("keydown", e => {
    if(e.key === "Escape"){
      document.querySelectorAll(".mask.show").forEach(m => m.classList.remove("show"));
    }
  });

  document.querySelectorAll(".kind").forEach(el => {
    el.onclick = async () => {
      document.querySelectorAll(".kind").forEach(x => x.classList.remove("on"));
      el.classList.add("on");
      kind = el.dataset.kind;
      catId = "";
      document.getElementById("title").textContent = kind === "clothes" ? "全部服装" : "全部妆面套餐";
      await loadCats();
      loadItems();
    };
  });

  /* 搜索：边打边筛，停手 180ms 再查，避免每敲一个字都请求 */
  const kwEl = document.getElementById("kw");
  const searchBox = document.getElementById("search");
  let kwTimer = null;
  kwEl.oninput = () => {
    searchBox.classList.toggle("has", kwEl.value.length > 0);
    clearTimeout(kwTimer);
    kwTimer = setTimeout(() => { kw = kwEl.value; loadItems(); }, 180);
  };
  kwEl.onkeydown = e => {
    if(e.key === "Enter"){ clearTimeout(kwTimer); kw = kwEl.value; loadItems(); }
  };
  document.getElementById("kwClr").onclick = () => {
    kwEl.value = "";
    kw = "";
    searchBox.classList.remove("has");
    loadItems();
    kwEl.focus();
  };

  (async function init(){
    const kd = new URLSearchParams(location.search).get("kind");
    if(kd === "makeup"){
      kind = "makeup";
      document.querySelectorAll(".kind").forEach(x => x.classList.toggle("on", x.dataset.kind === "makeup"));
      document.getElementById("title").textContent = "全部妆面套餐";
    }
    await loadCats();
    /* 支持 ?q=港风 带着搜索词进来 */
    const q0 = new URLSearchParams(location.search).get("q");
    if(q0){
      kwEl.value = q0;
      kw = q0;
      searchBox.classList.add("has");
    }
    await loadItems();
    /* 支持 ?id=1 直接开详情，方便分享某一件 */
    const did = new URLSearchParams(location.search).get("id");
    if(did){
      const i = items.findIndex(o => String(o.id) === did);
      if(i >= 0) openDetail(i);
    }
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
