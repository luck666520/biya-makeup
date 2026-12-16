<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>订单管理 · 彼雅妆造后台</title>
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
  header{
    position:sticky;top:0;z-index:20;
    background:rgba(250,247,241,.92);backdrop-filter:blur(12px);
    border-bottom:1px solid var(--line);
  }
  .nav{max-width:960px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:baseline;gap:12px;}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .sub{font-size:11px;color:var(--ink-3);letter-spacing:2px;}
  .nav .who{font-size:12.5px;color:var(--ink-3);}
  .nav .who b{font-weight:500;color:var(--ink-2);}

  main{max-width:960px;margin:0 auto;padding:24px 24px 70px;}

  .stat{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:22px;}
  .stat .cell{
    flex:1;min-width:120px;background:var(--card);border:1px solid var(--line);
    border-radius:12px;padding:14px 16px;
  }
  .stat .k{font-size:11.5px;color:var(--ink-3);letter-spacing:1px;}
  .stat .v{font-size:23px;font-weight:600;color:var(--ink);margin-top:2px;letter-spacing:.5px;}
  .stat .cell.warn .v{color:var(--gold-d);}

  .tabs{display:flex;gap:9px;flex-wrap:wrap;margin-bottom:20px;}
  .tab{
    font-size:12.5px;letter-spacing:1px;color:var(--ink-2);
    padding:8px 16px;border-radius:999px;border:1px solid var(--line);
    background:#fff;cursor:pointer;transition:.2s;user-select:none;
  }
  .tab:hover{border-color:#d6c6b0;}
  .tab.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}

  .order{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    padding:20px 22px;margin-bottom:14px;
  }
  .order-top{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:14px;}
  .ono{font-size:12px;color:var(--ink-3);letter-spacing:.5px;
    font-family:ui-monospace,Menlo,Consolas,monospace;}
  .badge{font-size:11.5px;letter-spacing:1px;padding:4px 11px;border-radius:999px;white-space:nowrap;}
  .b0{background:#fbf3e4;color:#9a7233;}
  .b1{background:#eef5ef;color:#2f5340;}
  .b2{background:#eef0f5;color:#4a5570;}
  .b3{background:#f2f0ec;color:#6f6355;}
  .b4{background:#f4f2ef;color:#9c9083;}
  .b5{background:#fbeeeb;color:#b4533f;}

  .who-line{
    display:flex;align-items:center;gap:8px;margin-bottom:12px;
    font-size:13px;letter-spacing:.5px;
  }
  .who-line .nm{font-weight:600;}
  .who-line .ph{font-size:11.5px;color:var(--ink-3);
    font-family:ui-monospace,Menlo,Consolas,monospace;}

  .row{display:flex;gap:10px;font-size:13px;margin-bottom:9px;}
  .row .k{color:var(--ink-3);flex:0 0 62px;letter-spacing:1px;}
  .row .v{color:var(--ink);flex:1;min-width:0;}
  .row .v.dim{color:var(--ink-2);}
  .amount{color:var(--gold-d);font-weight:600;}

  .reason{
    margin-top:12px;padding:11px 14px;border-radius:9px;
    background:#fbeeeb;color:#8c4b3a;font-size:12.5px;line-height:1.8;
  }
  .order-foot{
    display:flex;justify-content:flex-end;gap:10px;flex-wrap:wrap;
    margin-top:16px;padding-top:14px;border-top:1px dashed var(--line);
  }
  .btn{
    font-size:12.5px;letter-spacing:1px;padding:8px 20px;border-radius:999px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;font-family:inherit;
  }
  .btn:hover{border-color:#d3c3ad;color:var(--ink);}
  .btn.primary{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .btn.primary:hover{background:#241c15;}
  .btn.ok{border-color:#cfdcd2;color:var(--green);}
  .btn.ok:hover{background:#eef5ef;border-color:#b9cdbf;}
  .btn.danger:hover{border-color:#e2c2ba;color:var(--red);}

  .empty{
    padding:70px 20px;text-align:center;
    border:1px dashed var(--line);border-radius:14px;
    color:var(--ink-3);font-size:13px;letter-spacing:1px;
    background:rgba(255,255,255,.5);
  }

  .toast{
    position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;
    font-size:13px;letter-spacing:1px;padding:13px 24px;border-radius:999px;
    opacity:0;pointer-events:none;transition:.28s;z-index:99;max-width:86vw;text-align:center;
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  .mask{
    position:fixed;inset:0;background:rgba(51,41,31,.42);z-index:80;
    display:none;align-items:center;justify-content:center;padding:24px;
  }
  .mask.show{display:flex;}
  .dlg{
    background:var(--card);border-radius:16px;padding:26px 26px 22px;
    max-width:400px;width:100%;border:1px solid var(--line);
  }
  .dlg h3{margin:0 0 6px;font-size:15px;letter-spacing:2px;}
  .dlg p{margin:0 0 16px;font-size:12px;color:var(--ink-3);line-height:1.9;}
  .dlg textarea{
    width:100%;font-family:inherit;font-size:13px;color:var(--ink);
    padding:11px 13px;border:1px solid var(--line);border-radius:10px;
    background:#fff;outline:none;resize:vertical;min-height:90px;line-height:1.7;
  }
  .dlg textarea:focus{border-color:#cdb79b;}
  .dlg .foot{display:flex;gap:10px;margin-top:16px;}
  .dlg .foot button{
    flex:1;font-family:inherit;font-size:12.5px;letter-spacing:1px;
    padding:11px 0;border-radius:999px;cursor:pointer;transition:.2s;
  }
  .dlg .cancel{background:#fff;border:1px solid var(--line);color:var(--ink-2);}
  .dlg .sure{background:var(--red);border:none;color:#fff;}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:18px 16px 60px;}
    .row .k{flex:0 0 56px;}
    .stat .cell{min-width:calc(50% - 5px);}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <h1>订单管理</h1>
      <span class="sub">彼雅妆造 · 后台</span>
    </div>
    <div style="display:flex;align-items:center;gap:14px;">
      <a href="/goods.jsp" style="font-size:12.5px;color:var(--ink-2);text-decoration:none;">商品维护</a>
      <a href="/" style="font-size:12.5px;color:var(--ink-2);text-decoration:none;">首页</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="stat" id="stat"></div>
  <div class="tabs" id="tabs"></div>
  <div id="list"></div>
</main>

<div class="toast" id="toast"></div>

<div class="mask" id="mask">
  <div class="dlg">
    <h3>驳回这一单</h3>
    <p>理由会直接显示在顾客的订单上，写清楚要改什么，比如换个时段、换件衣服。</p>
    <textarea id="reasonInput" maxlength="200" placeholder="例如：这个时段妆造师已经排满了，麻烦换到下午三点以后。"></textarea>
    <div class="foot">
      <button class="cancel" onclick="closeReject()">取消</button>
      <button class="sure" onclick="doReject()">确认驳回</button>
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
  else if(user && user.role !== 2 && user.role !== 3){
    document.body.innerHTML = `<div style="max-width:460px;margin:120px auto;padding:0 24px;text-align:center;
      font-size:13px;line-height:2.2;color:#6f6355;">
      这个操作只有店员能做。<br>
      <a href="/" style="color:#a8815a;">回首页</a>　
      <a href="/my.jsp" style="color:#a8815a;">看我的订单</a>
      </div>`;
    throw new Error("forbidden");
  }

  document.getElementById("who").innerHTML =
    user ? `<b>${user.username}</b> · ${user.roleName}` : "";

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

  const TABS = [
    { v: "", n: "全部" },
    { v: 0, n: "待审核" },
    { v: 1, n: "已确认" },
    { v: 2, n: "已改期" },
    { v: 3, n: "已完成" },
    { v: 4, n: "已取消" },
    { v: 5, n: "已驳回" }
  ];
  let cur = "";

  const tabsEl = document.getElementById("tabs");
  tabsEl.innerHTML = TABS.map(t =>
    `<span class="tab${t.v === "" ? " on" : ""}" data-v="${t.v}">${t.n}</span>`
  ).join("");
  tabsEl.querySelectorAll(".tab").forEach(el => {
    el.onclick = () => {
      tabsEl.querySelectorAll(".tab").forEach(x => x.classList.remove("on"));
      el.classList.add("on");
      cur = el.dataset.v;
      load();
    };
  });

  async function api(url, opt){
    const res = await fetch(url, opt || { headers: authHeaders() });
    if(res.status === 401){
      localStorage.removeItem(TOKEN_KEY);
      location.href = "/login.jsp";
      throw new Error("401");
    }
    return res.json();
  }

  async function load(){
    const box = document.getElementById("list");
    box.innerHTML = `<div class="empty">正在读取订单</div>`;
    let data;
    try{
      const url = "/api/order/list" + (cur === "" ? "" : ("?status=" + cur));
      data = await api(url);
    }catch(e){
      box.innerHTML = `<div class="empty">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(data.code !== 0){
      box.innerHTML = `<div class="empty">${data.msg || "没读到订单"}</div>`;
      return;
    }
    const list = data.data || [];
    renderStat(list);
    if(!list.length){
      box.innerHTML = `<div class="empty">这个状态下没有订单</div>`;
      return;
    }
    box.innerHTML = list.map(render).join("");
    box.querySelectorAll("[data-act]").forEach(btn => {
      btn.onclick = () => {
        const id = Number(btn.dataset.id);
        const act = btn.dataset.act;
        if(act === "reject"){ openReject(id); }
        else{ doAct(id, act); }
      };
    });
  }

  function renderStat(list){
    const count = s => list.filter(o => o.status === s).length;
    const sum = list.filter(o => o.status === 3).reduce((a, b) => a + Number(b.amount || 0), 0);
    document.getElementById("stat").innerHTML = `
      <div class="cell warn"><div class="k">待审核</div><div class="v">${count(0)}</div></div>
      <div class="cell"><div class="k">已确认</div><div class="v">${count(1)}</div></div>
      <div class="cell"><div class="k">已完成</div><div class="v">${count(3)}</div></div>
      <div class="cell"><div class="k">已完成妆面收入</div><div class="v">${sum % 1 === 0 ? sum : sum.toFixed(2)}</div></div>`;
  }

  function render(o){
    const clothes = (o.clothesList || []).map(c => c.clothesName).join("、");
    const canAudit = o.status === 0 || o.status === 2;
    const canFinish = o.status === 1;
    return `
      <div class="order">
        <div class="order-top">
          <span class="ono">${o.orderNo}</span>
          <span class="badge b${o.status}">${o.statusName}</span>
        </div>
        <div class="who-line">
          <span class="nm">${o.username || "顾客"}</span>
          <span>下单于 ${(o.createTime || "").replace("T", " ").slice(0, 16)}</span>
        </div>
        <div class="row"><span class="k">档期</span><span class="v">${o.orderDate}　${o.timeSlot}</span></div>
        ${clothes ? `<div class="row"><span class="k">服装</span><span class="v">${clothes}</span></div>` : ""}
        ${o.makeupName ? `<div class="row"><span class="k">妆面</span><span class="v">${o.makeupName}　¥${Number(o.makeupPrice || 0)}</span></div>` : ""}
        ${o.avatarName ? `<div class="row"><span class="k">角色</span><span class="v">${o.avatarName}</span></div>` : ""}
        <div class="row"><span class="k">金额</span><span class="v amount">¥${Number(o.amount || 0).toFixed(0)}</span></div>
        ${o.remark ? `<div class="row"><span class="k">备注</span><span class="v dim">${o.remark}</span></div>` : ""}
        ${o.rejectReason ? `<div class="reason">驳回理由：${o.rejectReason}</div>` : ""}
        <div class="order-foot">
          ${canAudit ? `<button class="btn danger" data-act="reject" data-id="${o.id}">驳回</button>` : ""}
          ${canAudit ? `<button class="btn primary" data-act="confirm" data-id="${o.id}">确认接单</button>` : ""}
          ${canFinish ? `<button class="btn ok" data-act="finish" data-id="${o.id}">标记完成</button>` : ""}
        </div>
      </div>`;
  }

  async function doAct(id, act){
    const label = { confirm: "确认接单", finish: "标记完成" }[act] || act;
    if(!confirm("确定「" + label + "」吗？")){ return; }
    try{
      const data = await api("/api/order/" + id + "/" + act, { method: "PUT", headers: authHeaders() });
      if(data.code !== 0){ toast(data.msg || "操作失败"); return; }
      toast("已" + label);
      load();
    }catch(e){}
  }

  let rejectingId = null;
  function openReject(id){
    rejectingId = id;
    document.getElementById("reasonInput").value = "";
    document.getElementById("mask").classList.add("show");
    setTimeout(() => document.getElementById("reasonInput").focus(), 60);
  }
  function closeReject(){
    rejectingId = null;
    document.getElementById("mask").classList.remove("show");
  }
  async function doReject(){
    const reason = document.getElementById("reasonInput").value.trim();
    if(!reason){ toast("驳回要写个理由，方便顾客知道怎么改"); return; }
    try{
      const url = "/api/order/" + rejectingId + "/reject?reason=" + encodeURIComponent(reason);
      const data = await api(url, { method: "PUT", headers: authHeaders() });
      if(data.code !== 0){ toast(data.msg || "驳回失败"); return; }
      closeReject();
      toast("已驳回");
      load();
    }catch(e){}
  }

  load();
</script>
<script src="/js/account.js"></script>
</body>
</html>
