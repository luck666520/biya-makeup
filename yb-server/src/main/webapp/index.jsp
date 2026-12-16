<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="com.yb.vo.LoginVO" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>彼雅妆造 · 角色向妆造预约</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;
    --ink-2:#6f6355;
    --ink-3:#9c9083;
    --line:#e7ded1;
    --bg:#faf7f1;
    --card:#ffffff;
    --gold:#a8815a;
    --gold-d:#8c6844;
    --green:#2f5340;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  html{scroll-behavior:smooth;}
  html,body{overflow-x:hidden;}
  body{
    margin:0;background:var(--bg);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;
    line-height:1.6;
  }
  a{text-decoration:none;color:inherit;}
  .wrap{max-width:1120px;margin:0 auto;padding:0 32px;}

  /* ---------- 顶栏 ---------- */
  header{
    position:sticky;top:0;z-index:20;
    background:rgba(250,247,241,.86);
    backdrop-filter:blur(14px);
    border-bottom:1px solid var(--line);
  }
  .nav{
    display:flex;align-items:center;justify-content:space-between;
    height:72px;
  }
  .logo{display:flex;align-items:baseline;gap:10px;}
  .logo .cn{font-size:20px;letter-spacing:5px;font-weight:600;}
  .logo .en{font-size:10px;letter-spacing:3px;color:var(--gold);text-transform:uppercase;}
  .menu{display:flex;align-items:center;gap:34px;}
  .menu a{
    font-size:13.5px;color:var(--ink-2);letter-spacing:1px;
    position:relative;padding:6px 0;transition:color .2s;
  }
  .menu a::after{
    content:"";position:absolute;left:0;right:0;bottom:0;height:1px;
    background:var(--gold);transform:scaleX(0);transform-origin:left;transition:transform .24s;
  }
  .menu a:hover{color:var(--ink);}
  .menu a:hover::after{transform:scaleX(1);}
  .nav-right{display:flex;align-items:center;gap:16px;}
  .link-mini{
    font-size:13px;color:var(--ink-2);letter-spacing:1px;
    padding:8px 2px;cursor:pointer;transition:color .2s;
    max-width:90px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;
  }
  .link-mini:hover{color:var(--ink);}
  .btn-mini{
    font-size:13px;letter-spacing:1px;
    padding:9px 20px;border-radius:999px;
    background:var(--ink);color:#f7f2e9;
    transition:background .2s, transform .2s;
  }
  .btn-mini:hover{background:#4a3d2e;transform:translateY(-1px);}

  /* ---------- Hero ---------- */
  .hero{position:relative;overflow:hidden;border-bottom:1px solid var(--line);background:#faf7f1;}
  .hero-img{
    position:absolute;inset:0;
    background-image:url("/img/bg-blossom.jpg");
    background-size:cover;
    background-position:center 38%;
    transform:scale(1.04);
  }
  .hero-mask{
    position:absolute;inset:0;
    background:
      linear-gradient(100deg,rgba(250,247,241,.98) 0%,rgba(250,247,241,.95) 24%,rgba(250,247,241,.78) 40%,rgba(250,247,241,.28) 63%,rgba(250,247,241,0) 84%),
      linear-gradient(180deg,rgba(250,247,241,.40) 0%,rgba(250,247,241,0) 26%,rgba(250,247,241,0) 72%,rgba(250,247,241,.52) 100%);
  }
  .hero::after{
    content:"";position:absolute;left:0;right:0;bottom:0;height:110px;
    background:linear-gradient(180deg,rgba(250,247,241,0),var(--bg));
    pointer-events:none;
  }
  .hero-inner{
    position:relative;z-index:1;
    min-height:540px;
    display:flex;flex-direction:column;justify-content:center;
    padding:104px 32px 112px;
  }
  .hero .eyebrow{
    font-size:12px;letter-spacing:5px;color:var(--gold);
    text-transform:uppercase;margin:0 0 22px;
  }
  .hero h1{
    margin:0 0 22px;
    font-size:44px;line-height:1.36;font-weight:600;letter-spacing:2px;
    max-width:520px;
  }
  .hero h1 em{font-style:normal;color:var(--gold-d);}
  .hero p.lead{
    margin:0 0 36px;max-width:430px;
    font-size:14.5px;line-height:2;color:#5d5145;
  }
  .hero-actions{display:flex;gap:14px;flex-wrap:wrap;align-items:center;}
  .btn-primary{
    display:inline-flex;align-items:center;gap:10px;
    padding:15px 34px;border-radius:999px;
    background:var(--ink);color:#f9f5ed;
    font-size:14px;letter-spacing:1.5px;
    transition:background .22s, transform .22s, box-shadow .22s;
  }
  .btn-primary:hover{background:#4a3d2e;transform:translateY(-2px);box-shadow:0 14px 28px -18px rgba(51,41,31,.9);}
  .btn-ghost{
    display:inline-flex;align-items:center;gap:8px;
    padding:14px 30px;border-radius:999px;
    border:1px solid var(--line);background:rgba(255,255,255,.7);
    font-size:14px;letter-spacing:1.5px;color:var(--ink-2);
    transition:border-color .22s,color .22s,background .22s;
  }
  .btn-ghost:hover{border-color:#d3c3ad;color:var(--ink);background:#fff;}

  /* ---------- 分类条 ---------- */
  .cats{
    display:flex;gap:10px;flex-wrap:wrap;
    padding:26px 0 0;
  }
  .cat{
    font-size:13px;letter-spacing:1px;color:var(--ink-2);
    padding:9px 20px;border-radius:999px;
    border:1px solid var(--line);background:#fff;
    cursor:pointer;transition:.2s;user-select:none;
  }
  .cat:hover{border-color:#d6c6b0;color:var(--ink);}
  .cat.active{background:var(--ink);color:#f8f4ec;border-color:var(--ink);}

  /* ---------- 区块 ---------- */
  section.block{padding:74px 0 0;}
  .sec-head{
    display:flex;align-items:flex-end;justify-content:space-between;gap:20px;
    flex-wrap:wrap;
    margin-bottom:32px;padding-bottom:20px;border-bottom:1px solid var(--line);
  }
  .sec-head > div{min-width:0;flex:1 1 auto;}
  .sec-head h2{
    margin:0;font-size:24px;font-weight:600;letter-spacing:3px;
  }
  .sec-head .sub{
    margin:9px 0 0;font-size:13px;color:var(--ink-3);letter-spacing:.5px;
  }
  .sec-head .more{
    font-size:12.5px;color:var(--gold);letter-spacing:1px;white-space:nowrap;
  }

  .grid{display:grid;gap:22px;}
  .grid-3{grid-template-columns:repeat(auto-fill,minmax(280px,340px));}
  .grid-2{grid-template-columns:repeat(auto-fill,minmax(280px,520px));}

  /* 商品多了以后按容器宽度铺满，别在右边留一大片空 */
  #clothList{grid-template-columns:repeat(auto-fill,minmax(230px,1fr));}
  /* 妆面卡是左图右文，格子要宽一些，否则文字被挤成竖排 */
  #mkList{grid-template-columns:repeat(auto-fill,minmax(330px,1fr));}

  /* 服装卡 */
  .card-cloth{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    overflow:hidden;cursor:pointer;
    transition:transform .24s ease, box-shadow .24s ease, border-color .24s ease;
  }
  .card-cloth:hover{transform:translateY(-4px);box-shadow:0 22px 40px -30px rgba(51,41,31,.8);border-color:#dccdb8;}
  .ph{
    position:relative;aspect-ratio:3/4;overflow:hidden;
    background:radial-gradient(circle at 50% 40%,#fdf9f3 0%,#f3e9da 58%,#eadfcc 100%);
  }
  .ph img{width:100%;height:100%;object-fit:cover;display:block;transition:transform .6s ease;}
  .card-cloth:hover .ph img{transform:scale(1.04);}
  .ph.noimg::before{
    content:"";position:absolute;inset:16%;border:1px solid rgba(168,129,90,.22);border-radius:10px;
  }
  .ph.noimg::after{
    content:attr(data-name);
    position:absolute;inset:0;
    display:flex;align-items:center;justify-content:center;
    font-size:14px;letter-spacing:4px;color:#a08c76;
  }
  .ph .tagline{
    position:absolute;left:12px;top:12px;
    font-size:11px;letter-spacing:1px;
    padding:5px 12px;border-radius:999px;
    background:rgba(255,255,255,.9);color:var(--ink-2);
  }
  .card-body{padding:18px 20px 20px;}
  .card-body h3{margin:0 0 8px;font-size:16px;font-weight:600;letter-spacing:1px;}
  .card-meta{
    display:flex;align-items:center;gap:10px;flex-wrap:wrap;
    font-size:12px;color:var(--ink-3);
  }
  .card-meta .dot-sep{width:3px;height:3px;border-radius:50%;background:#cfc3b3;}
  .card-foot{
    display:flex;align-items:center;justify-content:space-between;
    margin-top:16px;padding-top:14px;border-top:1px dashed var(--line);
  }
  .card-foot .go{font-size:12.5px;color:var(--gold);letter-spacing:1px;}
  .card-foot .price-tag{font-size:15px;font-weight:600;letter-spacing:0;}
  .card-foot .price-tag i{font-size:11px;font-style:normal;font-weight:400;opacity:.6;margin-left:3px;letter-spacing:1px;}

  /* 妆面卡 */
  .card-mk{
    display:flex;gap:20px;align-items:stretch;
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    padding:20px;cursor:pointer;
    transition:transform .24s ease, box-shadow .24s ease, border-color .24s ease;
  }
  .card-mk:hover{transform:translateY(-3px);box-shadow:0 20px 36px -30px rgba(51,41,31,.8);border-color:#dccdb8;}
  .card-mk .thumb{
    flex:0 0 128px;height:144px;border-radius:10px;overflow:hidden;
    background:radial-gradient(circle at 50% 40%,#fdf9f3 0%,#f3e9da 58%,#eadfcc 100%);
    position:relative;
  }
  .card-mk .thumb img{width:100%;height:100%;object-fit:cover;}
  .card-mk .thumb.noimg::before{
    content:"";position:absolute;inset:14%;border:1px solid rgba(168,129,90,.22);border-radius:8px;
  }
  .card-mk .thumb.noimg::after{
    content:attr(data-name);
    position:absolute;inset:0;display:flex;align-items:center;justify-content:center;
    font-size:12px;letter-spacing:2px;color:#a08c76;text-align:center;padding:10px;line-height:1.7;
  }
  .card-mk .info{flex:1;display:flex;flex-direction:column;justify-content:center;}
  .card-mk h3{margin:0 0 10px;font-size:16.5px;font-weight:600;letter-spacing:1px;}
  .card-mk .desc{margin:0 0 14px;font-size:12.5px;color:var(--ink-3);letter-spacing:.5px;}
  .card-mk .price-row{display:flex;align-items:baseline;gap:6px;}
  .card-mk .price{font-size:22px;font-weight:600;color:var(--gold-d);letter-spacing:.5px;}
  .card-mk .unit{font-size:12px;color:var(--ink-3);}

  /* 流程 */
  .steps{display:grid;grid-template-columns:repeat(4,1fr);gap:0;margin-top:8px;}
  .step{position:relative;padding:0 28px 0 0;}
  .step .no{
    font-size:12px;letter-spacing:2px;color:var(--gold);margin-bottom:16px;
  }
  .step h4{margin:0 0 10px;font-size:15px;font-weight:600;letter-spacing:1px;}
  .step p{margin:0;font-size:12.5px;color:var(--ink-3);line-height:1.9;}
  .step::after{
    content:"";position:absolute;top:6px;right:0;width:1px;height:calc(100% - 6px);
    background:var(--line);
  }
  .step:last-child::after{display:none;}

  .empty{
    padding:56px 24px;text-align:center;
    border:1px dashed var(--line);border-radius:14px;
    color:var(--ink-3);font-size:13px;letter-spacing:1px;
    background:rgba(255,255,255,.5);
  }

  footer{
    margin-top:88px;padding:44px 0 56px;
    border-top:1px solid var(--line);
    background:#f5f0e7;
  }
  .foot-inner{display:flex;justify-content:space-between;gap:32px;flex-wrap:wrap;}
  .foot-brand .cn{font-size:16px;letter-spacing:4px;font-weight:600;}
  .foot-brand p{margin:12px 0 0;font-size:12.5px;color:var(--ink-3);line-height:2;}
  .foot-links{display:flex;gap:56px;flex-wrap:wrap;}
  .foot-col h5{margin:0 0 14px;font-size:12px;letter-spacing:2px;color:var(--ink-3);font-weight:500;}
  .foot-col a{display:block;font-size:13px;color:var(--ink-2);margin-bottom:10px;transition:color .2s;}
  .foot-col a:hover{color:var(--gold-d);}
  .copyright{
    margin-top:40px;padding-top:22px;border-top:1px solid var(--line);
    font-size:12px;color:var(--ink-3);letter-spacing:.5px;
  }

  /* 提示条 */
  .toast{
    position:fixed;left:50%;bottom:44px;transform:translate(-50%,20px);
    background:rgba(51,41,31,.94);color:#f8f4ec;
    font-size:13px;letter-spacing:1px;
    padding:13px 26px;border-radius:999px;
    opacity:0;pointer-events:none;transition:.3s;z-index:99;
    backdrop-filter:blur(6px);
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:860px){
    .wrap{padding:0 20px;}
    .menu{display:none;}
    .nav{height:64px;}
    .logo .en{display:none;}
    .btn-mini{padding:8px 16px;font-size:12.5px;letter-spacing:.5px;}
    .hero-inner{padding:68px 20px 76px;min-height:auto;}
    .hero h1{font-size:31px;letter-spacing:1px;max-width:100%;}
    .hero p.lead{font-size:13.5px;max-width:100%;}
    .hero-mask{background:linear-gradient(180deg,rgba(250,247,241,.92) 0%,rgba(250,247,241,.85) 50%,rgba(250,247,241,.68) 100%);}
    .hero-img{background-position:center 32%;}
    .hero::after{height:70px;}
    .grid-3,.grid-2{grid-template-columns:1fr;}
    .steps{grid-template-columns:1fr;gap:26px;}
    .step::after{display:none;}
    .sec-head h2{font-size:20px;}
    section.block{padding:52px 0 0;}
    .foot-links{gap:32px;}
  }
</style>
</head>
<body>

<%--
  用 Servlet 表单登录后，登录信息在 session 里；这里同步一份到 localStorage，
  让其余走 token 调接口的页面也能直接用，两种登录方式互通。
--%>
<%
  Object _sessionUser = session.getAttribute("loginUser");
  if (_sessionUser instanceof com.yb.vo.LoginVO) {
    com.yb.vo.LoginVO _u = (com.yb.vo.LoginVO) _sessionUser;
%>
<script>
(function(){
  if(!localStorage.getItem("yb_token") && "<%= _u.getToken() %>" !== "null"){
    localStorage.setItem("yb_token", "<%= _u.getToken() %>");
    localStorage.setItem("yb_user", JSON.stringify({
      id: <%= _u.getId() %>,
      username: "<%= _u.getUsername() %>",
      role: <%= _u.getRole() %>,
      roleName: "<%= _u.getRoleName() %>"
    }));
  }
})();
</script>
<%
  }
%>

<header>
  <div class="wrap nav">
    <div class="logo">
      <span class="cn">彼雅妆造</span>
      <span class="en">Biya Studio</span>
    </div>
    <nav class="menu">
      <a href="#clothes">服装</a>
      <a href="#makeup">妆面</a>
      <a href="#flow">预约流程</a>
    </nav>
    <div class="nav-right">
      <a class="link-mini" href="/wish.jsp">心愿墙</a>
      <a class="link-mini" id="navAuth" href="/login.jsp">登录</a>
      <a class="btn-mini" onclick="book()">开始预约</a>
    </div>
  </div>
</header>

<div class="hero">
  <div class="hero-img"></div>
  <div class="hero-mask"></div>
  <div class="wrap hero-inner">
    <p class="eyebrow">Changsha · Costume &amp; Makeup</p>
    <h1>先成为她，<br>再<em>拍下她</em>。</h1>
    <p class="lead">
      汉服、旗袍、轻婚纱与写真妆面，按角色一套一套搭好。服装合身、妆面合戏，不用自己凑衣服、不用四处问妆娘。
    </p>
    <div class="hero-actions">
      <a class="btn-primary" onclick="book()">开始预约</a>
      <a class="btn-ghost" href="#clothes">先看看服装</a>
    </div>
  </div>
</div>

<main class="wrap">

  <div class="cats" id="clothCats"></div>

  <section class="block" id="clothes">
    <div class="sec-head">
      <div>
        <h2>服装</h2>
        <p class="sub">按角色挑，标注了尺码和风格，选中后可先看上身效果再定。</p>
      </div>
      <a class="more" href="/clothes">全部服装</a>
    </div>
    <div class="grid grid-3" id="clothList"></div>
  </section>

  <section class="block" id="makeup">
    <div class="sec-head">
      <div>
        <h2>妆面</h2>
        <p class="sub">跟着服装风格走，含妆造设计与到店上妆，标价即为到手价。</p>
      </div>
      <a class="more" href="/clothes-list.jsp?kind=makeup">全部套餐</a>
    </div>
    <div class="cats" id="mkCats" style="padding-bottom:26px;"></div>
    <div class="grid grid-2" id="mkList"></div>
  </section>

  <section class="block" id="flow">
    <div class="sec-head">
      <div>
        <h2>预约流程</h2>
        <p class="sub">四步定下一整套，档期由店员确认后锁定。</p>
      </div>
    </div>
    <div class="steps">
      <div class="step">
        <div class="no">01</div>
        <h4>建角色档案</h4>
        <p>写清要演的角色、身形数据与避雷要求，一次填好，之后下单都带着走。</p>
      </div>
      <div class="step">
        <div class="no">02</div>
        <h4>挑服装</h4>
        <p>按角色与尺码筛选，能直接看到库存状态，被约走的衣服不会重复下单。</p>
      </div>
      <div class="step">
        <div class="no">03</div>
        <h4>配妆面</h4>
        <p>选与服装同风格的妆造套餐，时长与价格都写在明面上。</p>
      </div>
      <div class="step">
        <div class="no">04</div>
        <h4>选档期下单</h4>
        <p>提交后店员确认档期，冲突的时段会提示，确认后到店即可。</p>
      </div>
    </div>
  </section>

</main>

<footer>
  <div class="wrap">
    <div class="foot-inner">
      <div class="foot-brand">
        <div class="cn">彼雅妆造</div>
        <p>
          角色向妆造预约服务平台<br>
          长沙 · 营业时间 10:00 — 20:00<br>
          到店前请提前一天预约，档期以店员确认为准。
        </p>
      </div>
      <div class="foot-links">
        <div class="foot-col">
          <h5>选衣服</h5>
          <a href="#clothes">服装</a>
          <a href="#makeup">妆面</a>
          <a href="#flow">预约流程</a>
        </div>
        <div class="foot-col">
          <h5>关于</h5>
          <a href="/about.jsp#intro">店铺介绍</a>
          <a href="/about.jsp#faq">常见问题</a>
          <a href="/about.jsp#contact">联系我们</a>
        </div>
      </div>
    </div>
    <div class="copyright">彼雅妆造 · 本站图片与文字仅供展示，正式版本上线前请以门店信息为准。</div>
  </div>
</footer>

<div class="toast" id="toast"></div>

<script>
  const API = "";
  const toastEl = document.getElementById("toast");
  let toastTimer = null;
  function toast(msg){
    toastEl.textContent = msg;
    toastEl.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2200);
  }
  /* 去预约页：可带一件服装或一个妆面过去 */
  function book(clothesId, makeupId){
    if(!localStorage.getItem("yb_token")){
      toast("先登录再预约");
      setTimeout(() => location.href = "/login.jsp", 900);
      return;
    }
    const q = [];
    if(clothesId) q.push("clothesId=" + clothesId);
    if(makeupId) q.push("makeupId=" + makeupId);
    location.href = "/booking.jsp" + (q.length ? "?" + q.join("&") : "");
  }

  function pick(r){ return (r && r.code === 0 && Array.isArray(r.data)) ? r.data : []; }

  function imgHtml(src, name, cls){
    if(!src) return "";
    return `<img src="${src}" alt="${name}" loading="lazy"
      onerror="this.parentNode.classList.add('noimg');this.remove();">`;
  }

  /* 服装 */
  let clothCatId = 0;
  let clothCats = [];

  async function loadClothCats(){
    const box = document.getElementById("clothCats");
    try{
      const r = await (await fetch(API + "/api/clothes/category/list")).json();
      clothCats = pick(r);
    }catch(e){ clothCats = []; }
    let html = `<span class="cat active" data-id="0">全部</span>`;
    html += clothCats.map(c => `<span class="cat" data-id="${c.id}">${c.categoryName}</span>`).join("");
    box.innerHTML = html;
    box.querySelectorAll(".cat").forEach(el => {
      el.onclick = () => {
        box.querySelectorAll(".cat").forEach(x => x.classList.remove("active"));
        el.classList.add("active");
        clothCatId = Number(el.dataset.id);
        loadClothes();
      };
    });
  }

  async function loadClothes(){
    const box = document.getElementById("clothList");
    box.innerHTML = `<div class="empty">正在加载服装</div>`;
    let list = [];
    try{
      const url = API + "/api/clothes/online" + (clothCatId ? ("?categoryId=" + clothCatId) : "");
      list = pick(await (await fetch(url)).json());
    }catch(e){}

    if(!list.length){
      box.innerHTML = `<div class="empty">这个分类下暂时还没有上架的服装</div>`;
      return;
    }
    const catName = id => (clothCats.find(c => c.id === id) || {}).categoryName || "";
    box.innerHTML = list.map(it => `
      <div class="card-cloth" onclick="book(${it.id})">
        <div class="ph" data-name="${it.clothesName}">
          ${it.coverImg ? `<img src="${it.coverImg}" alt="${it.clothesName}" loading="lazy"
            onerror="this.parentNode.classList.add('noimg');this.remove();">` : ""}
          <span class="tagline">${catName(it.categoryId) || "未分类"}</span>
        </div>
        <div class="card-body">
          <h3>${it.clothesName}</h3>
          <div class="card-meta">
            ${it.sizeInfo ? `<span>尺码 ${it.sizeInfo}</span>` : ""}
            ${it.sizeInfo && it.styleTag ? `<span class="dot-sep"></span>` : ""}
            ${it.styleTag ? `<span>${it.styleTag.split(";").filter(Boolean).join(" · ")}</span>` : ""}
          </div>
          <div class="card-foot">
            <span class="go price-tag">${Number(it.price || 0) > 0 ? `¥${Number(it.price).toFixed(0)}<i>一套</i>` : "去预约"}</span>
            <span class="go" style="color:var(--ink-3)">${it.status === 0 ? "可预约" : "维护中"}</span>
          </div>
        </div>
      </div>`).join("");
  }

  /* 妆面 */
  let mkCatId = 0;
  let mkCats = [];

  async function loadMkCats(){
    const box = document.getElementById("mkCats");
    try{
      const r = await (await fetch(API + "/api/makeup/category/list")).json();
      mkCats = pick(r);
    }catch(e){ mkCats = []; }
    let html = `<span class="cat active" data-id="0">全部</span>`;
    html += mkCats.map(c => `<span class="cat" data-id="${c.id}">${c.categoryName}</span>`).join("");
    box.innerHTML = html;
    box.querySelectorAll(".cat").forEach(el => {
      el.onclick = () => {
        box.querySelectorAll(".cat").forEach(x => x.classList.remove("active"));
        el.classList.add("active");
        mkCatId = Number(el.dataset.id);
        loadMakeup();
      };
    });
  }

  async function loadMakeup(){
    const box = document.getElementById("mkList");
    box.innerHTML = `<div class="empty">正在加载妆面</div>`;
    let list = [];
    try{
      const url = API + "/api/makeup/online" + (mkCatId ? ("?categoryId=" + mkCatId) : "");
      list = pick(await (await fetch(url)).json());
    }catch(e){}

    if(!list.length){
      box.innerHTML = `<div class="empty">这个分类下暂时还没有上架的妆面套餐</div>`;
      return;
    }
    const catName = id => (mkCats.find(c => c.id === id) || {}).categoryName || "";
    box.innerHTML = list.map(it => `
      <div class="card-mk" onclick="book(null, ${it.id})">
        <div class="thumb" data-name="${it.makeupName}">
          ${it.coverImg ? `<img src="${it.coverImg}" alt="${it.makeupName}" loading="lazy"
            onerror="this.parentNode.classList.add('noimg');this.remove();">` : ""}
        </div>
        <div class="info">
          <h3>${it.makeupName}</h3>
          <p class="desc">${catName(it.categoryId) || "未分类"}${it.duration ? " · 约 " + it.duration + " 分钟" : ""}</p>
          <div class="price-row">
            <span class="price">¥${Number(it.price).toFixed(0)}</span>
            <span class="unit">到店价</span>
          </div>
        </div>
      </div>`).join("");
  }

  loadClothCats().then(loadClothes);
  loadMkCats().then(loadMakeup);

  /* ---------- 登录态 ---------- */
  function logout(silent){
    localStorage.removeItem("yb_token");
    localStorage.removeItem("yb_user");
    if(!silent){ location.reload(); }
    else { resetNav(); }
  }

  function resetNav(){
    const el = document.getElementById("navAuth");
    el.textContent = "登录";
    el.removeAttribute("href");
    el.onclick = null;
    el.setAttribute("href", "/login.jsp");
  }

  (function initAuth(){
    const token = localStorage.getItem("yb_token");
    let user = null;
    try{ user = JSON.parse(localStorage.getItem("yb_user") || "null"); }catch(e){}

    if(!token || !user){ return; }

    const el = document.getElementById("navAuth");
    el.textContent = user.username || "我的";
    el.removeAttribute("href");
    el.onclick = () => location.href = "/my.jsp";
    el.title = "我的订单";

    /* 顾客多一个角色档案入口 */
    const av = document.createElement("a");
    av.className = "link-mini";
    av.href = "/avatar.jsp";
    av.textContent = "角色档案";
    el.parentNode.insertBefore(av, el);

    /* 定制需求入口 */
    const cu = document.createElement("a");
    cu.className = "link-mini";
    cu.href = "/custom.jsp";
    cu.textContent = "定制需求";
    el.parentNode.insertBefore(cu, el);

    /* 店员与管理员多一个后台入口 */
    if(user.role === 2 || user.role === 3){
      const a = document.createElement("a");
      a.className = "link-mini";
      a.href = "/admin.jsp";
      a.textContent = "后台";
      el.parentNode.insertBefore(a, el.nextSibling);
    }

    fetch("/api/user/me", { headers: { "Authorization": "Bearer " + token } })
      .then(r => r.json())
      .then(d => { if(d.code === 401 || d.code === 1){ logout(true); } })
      .catch(() => {});
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
