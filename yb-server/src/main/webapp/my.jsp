<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>我的订单 · 彼雅妆造</title>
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
    background:rgba(250,247,241,.9);backdrop-filter:blur(12px);
    border-bottom:1px solid var(--line);
  }
  .nav{max-width:820px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);cursor:pointer;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .who{font-size:12.5px;color:var(--ink-3);}

  main{max-width:820px;margin:0 auto;padding:26px 24px 70px;}

  .tabs{display:flex;gap:9px;flex-wrap:wrap;margin-bottom:24px;}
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
  .badge{
    font-size:11.5px;letter-spacing:1px;padding:4px 11px;border-radius:999px;
    white-space:nowrap;
  }
  .b0{background:#fbf3e4;color:#9a7233;}
  .b1{background:#eef5ef;color:#2f5340;}
  .b2{background:#eef0f5;color:#4a5570;}
  .b3{background:#f2f0ec;color:#6f6355;}
  .b4{background:#f4f2ef;color:#9c9083;}
  .b5{background:#fbeeeb;color:#b4533f;}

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
    display:flex;justify-content:flex-end;gap:10px;
    margin-top:16px;padding-top:14px;border-top:1px dashed var(--line);
  }
  .btn{
    font-size:12.5px;letter-spacing:1px;padding:8px 20px;border-radius:999px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;font-family:inherit;
  }
  .btn:hover{border-color:#d3c3ad;color:var(--ink);}
  .btn.danger:hover{border-color:#e2c2ba;color:var(--red);}

  .empty{
    padding:70px 20px;text-align:center;
    border:1px dashed var(--line);border-radius:14px;
    color:var(--ink-3);font-size:13px;letter-spacing:1px;
    background:rgba(255,255,255,.5);
  }
  .empty a{color:var(--gold);text-decoration:none;}

  .toast{
    position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;
    font-size:13px;letter-spacing:1px;padding:13px 24px;border-radius:999px;
    opacity:0;pointer-events:none;transition:.28s;z-index:99;max-width:86vw;text-align:center;
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:20px 16px 60px;}
    .row .k{flex:0 0 56px;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <span class="back" onclick="location.href='/'">返回</span>
      <h1>我的订单</h1>
    </div>
    <div style="display:flex;align-items:center;gap:14px;">
      <a href="/avatar.jsp" style="font-size:12.5px;color:var(--ink-2);text-decoration:none;">角色档案</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="tabs" id="tabs"></div>
  <div id="list"></div>
</main>

<div class="toast" id="toast"></div>

<script>
  const TOKEN_KEY = "yb_token";
  const USER_KEY = "yb_user";
  const token = localStorage.getItem(TOKEN_KEY);
  let user = null;
  try{ user = JSON.parse(localStorage.getItem(USER_KEY) || "null"); }catch(e){}

  if(!token){
    location.href = "/login.jsp";
  }

  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "";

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

  async function load(){
    const box = document.getElementById("list");
    box.innerHTML = `<div class="empty">正在读取订单</div>`;
    let res, data;
    try{
      const url = "/api/order/my" + (cur === "" ? "" : ("?status=" + cur));
      res = await fetch(url, { headers: authHeaders() });
      data = await res.json();
    }catch(e){
      box.innerHTML = `<div class="empty">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(res.status === 401){
      localStorage.removeItem(TOKEN_KEY);
      location.href = "/login.jsp";
      return;
    }
    if(data.code !== 0){
      box.innerHTML = `<div class="empty">${data.msg || "没读到订单"}</div>`;
      return;
    }
    const list = data.data || [];
    if(!list.length){
      box.innerHTML = `<div class="empty">这里还没有订单，去<a href="/#clothes">挑件衣服</a>吧</div>`;
      return;
    }
    box.innerHTML = list.map(render).join("");
    box.querySelectorAll("[data-cancel]").forEach(btn => {
      btn.onclick = () => cancelOrder(Number(btn.dataset.cancel));
    });
  }

  function render(o){
    const clothes = (o.clothesList || []).map(c => c.clothesName).join("、");
    const canCancel = o.status === 0 || o.status === 1 || o.status === 2;
    return `
      <div class="order">
        <div class="order-top">
          <span class="ono">${o.orderNo}</span>
          <span class="badge b${o.status}">${o.statusName}</span>
        </div>
        <div class="row"><span class="k">档期</span><span class="v">${o.orderDate}　${o.timeSlot}</span></div>
        ${clothes ? `<div class="row"><span class="k">服装</span><span class="v">${clothes}</span></div>` : ""}
        ${o.makeupName ? `<div class="row"><span class="k">妆面</span><span class="v">${o.makeupName}</span></div>` : ""}
        ${o.avatarName ? `<div class="row"><span class="k">角色</span><span class="v">${o.avatarName}</span></div>` : ""}
        <div class="row"><span class="k">金额</span><span class="v amount">¥${Number(o.amount || 0).toFixed(0)}</span></div>
        ${o.remark ? `<div class="row"><span class="k">备注</span><span class="v dim">${o.remark}</span></div>` : ""}
        ${o.rejectReason ? `<div class="reason">店家回复：${o.rejectReason}</div>` : ""}
        <div class="order-foot">
          ${canCancel ? `<button class="btn danger" data-cancel="${o.id}">取消预约</button>` : ""}
        </div>
      </div>`;
  }

  async function cancelOrder(id){
    if(!confirm("确定取消这一单吗？取消后衣服和档期会释放给其他人。")){ return; }
    try{
      const res = await fetch("/api/order/" + id + "/cancel", { method: "PUT", headers: authHeaders() });
      const data = await res.json();
      if(data.code !== 0){
        toast(data.msg || "取消失败");
        return;
      }
      toast("已取消");
      load();
    }catch(e){
      toast("连不上后端");
    }
  }

  load();
</script>
<script src="/js/account.js"></script>
</body>
</html>
