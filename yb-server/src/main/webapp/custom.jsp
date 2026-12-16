<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>定制需求 · 彼雅妆造</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--card:#fffdfa;
    --gold:#a8815a;--gold-d:#8c6844;--red:#b4533f;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  html,body{overflow-x:hidden;}
  body{
    margin:0;background:var(--bg);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;line-height:1.6;
  }
  header{position:sticky;top:0;z-index:20;background:rgba(250,247,241,.92);
    backdrop-filter:blur(12px);border-bottom:1px solid var(--line);}
  .nav{max-width:1000px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);text-decoration:none;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .right{display:flex;align-items:center;gap:14px;font-size:12.5px;}
  .nav .right a{color:var(--ink-2);text-decoration:none;}
  .nav .who{color:var(--ink-3);}

  main{max-width:1000px;margin:0 auto;padding:24px 24px 90px;}

  .bar{display:flex;align-items:center;justify-content:space-between;gap:14px;margin-bottom:18px;flex-wrap:wrap;}
  .tabs{display:flex;gap:8px;}
  .tab{font-size:13px;letter-spacing:1.5px;padding:9px 22px;border-radius:10px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);cursor:pointer;transition:.2s;user-select:none;}
  .tab.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .btn{
    font:inherit;font-size:13px;letter-spacing:1.5px;padding:10px 22px;border-radius:10px;
    border:1px solid var(--ink);background:var(--ink);color:#f8f4ec;cursor:pointer;transition:.2s;
  }
  .btn:hover{background:#4a3d2f;border-color:#4a3d3f;}
  .btn.ghost{background:#fff;color:var(--ink-2);border-color:var(--line);}
  .btn.ghost:hover{border-color:var(--gold);color:var(--ink);background:#fff;}
  .btn.sm{font-size:12px;padding:7px 15px;letter-spacing:1px;}
  .btn.danger{background:#fff;color:var(--red);border-color:#e2c8c1;}
  .btn.danger:hover{background:#fdf3f1;}

  .list{display:flex;flex-direction:column;gap:12px;}
  .item{
    background:var(--card);border:1px solid var(--line);border-radius:13px;
    padding:17px 20px;cursor:pointer;transition:.2s;
  }
  .item:hover{border-color:#dccdb8;box-shadow:0 16px 30px -28px rgba(51,41,31,.9);}
  .item .top{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:7px;}
  .item .no{font-size:12px;color:var(--ink-3);letter-spacing:.5px;font-variant-numeric:tabular-nums;}
  .item h3{margin:0;font-size:15px;font-weight:600;letter-spacing:.5px;}
  .item .desc{font-size:13px;color:var(--ink-2);line-height:1.7;
    display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;}
  .item .foot{display:flex;gap:18px;flex-wrap:wrap;margin-top:10px;padding-top:10px;
    border-top:1px dashed var(--line);font-size:12.5px;color:var(--ink-3);}
  .item .foot b{color:var(--gold-d);font-weight:600;}

  .pill{font-size:11.5px;letter-spacing:.5px;padding:3px 10px;border-radius:999px;white-space:nowrap;}
  .s0{background:#fdf1e3;color:#a5732c;}
  .s1{background:#eaf1f7;color:#3f6d97;}
  .s2{background:#f2ecf7;color:#6d4c8f;}
  .s3{background:#eaf3ea;color:#4a7a4a;}
  .s4{background:#f1efec;color:#8a8076;}

  .empty{border:1px dashed var(--line);border-radius:13px;padding:70px 20px;
    text-align:center;color:var(--ink-3);font-size:13px;letter-spacing:1px;background:rgba(255,255,255,.5);}

  /* 弹窗 */
  .mask{
    position:fixed;inset:0;background:rgba(41,32,23,.42);z-index:50;
    display:flex;align-items:center;justify-content:center;padding:24px;
    opacity:0;pointer-events:none;transition:.24s;
  }
  .mask.show{opacity:1;pointer-events:auto;}
  .dialog{
    width:100%;max-width:620px;max-height:88vh;overflow:auto;
    background:var(--card);border-radius:16px;padding:26px 28px;
    box-shadow:0 40px 80px -50px rgba(41,32,23,.9);
    transform:translateY(14px);transition:.24s;
  }
  .mask.show .dialog{transform:translateY(0);}
  .dialog .dh{display:flex;align-items:flex-start;justify-content:space-between;gap:14px;margin-bottom:18px;}
  .dialog h2{margin:0;font-size:17px;font-weight:600;letter-spacing:2px;}
  .dialog .x{font-size:22px;line-height:1;color:var(--ink-3);cursor:pointer;user-select:none;padding:0 4px;}
  .dialog .x:hover{color:var(--ink);}

  .field{margin-bottom:16px;}
  .field > label{display:block;font-size:12.5px;letter-spacing:1px;color:var(--ink-2);margin-bottom:7px;}
  .field > label em{font-style:normal;color:var(--red);margin-left:3px;}
  .field input,.field select,.field textarea{
    width:100%;font:inherit;font-size:13.5px;color:var(--ink);
    padding:11px 13px;border-radius:9px;border:1px solid var(--line);background:#fff;
    outline:none;transition:.2s;
  }
  .field textarea{resize:vertical;min-height:96px;line-height:1.7;}
  .field input:focus,.field select:focus,.field textarea:focus{border-color:#cdb79b;}
  .field .hint{font-size:11.5px;color:var(--ink-3);margin-top:5px;}
  .row{display:grid;grid-template-columns:1fr 1fr;gap:14px;}

  /* 参考图上传 */
  .ups{display:flex;gap:10px;flex-wrap:wrap;align-items:center;}
  .up{position:relative;width:74px;height:94px;border-radius:9px;overflow:hidden;
    border:1px solid var(--line);background:#f4efe6;}
  .up img{width:100%;height:100%;object-fit:cover;display:block;}
  .up b{position:absolute;top:3px;right:3px;width:18px;height:18px;border-radius:50%;
    background:rgba(51,41,31,.72);color:#fff;font-size:12px;line-height:18px;text-align:center;
    cursor:pointer;font-weight:400;font-style:normal;}
  .up b:hover{background:rgba(180,83,63,.9);}
  .upadd{width:74px;height:94px;border-radius:9px;border:1px dashed var(--line-2);
    display:flex;align-items:center;justify-content:center;color:var(--ink-3);
    font-size:20px;cursor:pointer;transition:.2s;background:#fff;}
  .upadd:hover{border-color:var(--gold);color:var(--gold);}
  .upadd.busy{font-size:11.5px;letter-spacing:1px;}
  .krefs img{width:62px;height:78px;object-fit:cover;border-radius:6px;
    border:1px solid var(--line);margin:0 8px 8px 0;}

  .kv{display:grid;grid-template-columns:92px 1fr;gap:9px 14px;font-size:13px;
    padding:15px 17px;background:#f8f4ed;border-radius:11px;margin-bottom:18px;}
  .kv .k{color:var(--ink-3);letter-spacing:.5px;}
  .kv .v{color:var(--ink);word-break:break-all;white-space:pre-wrap;}

  .acts{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:20px;}

  .msgs{max-height:260px;overflow:auto;display:flex;flex-direction:column;gap:9px;
    padding:14px;background:#f8f4ed;border-radius:11px;margin-bottom:14px;}
  .msg{max-width:78%;padding:9px 13px;border-radius:12px;font-size:12.8px;line-height:1.6;
    background:#fff;border:1px solid var(--line);white-space:pre-wrap;word-break:break-word;}
  .msg.me{align-self:flex-end;background:#f2e7d8;border-color:#e4d2b9;}
  .msg .who{display:block;font-size:11px;color:var(--ink-3);margin-bottom:3px;letter-spacing:.5px;}
  .msg.none{align-self:center;background:transparent;border:none;color:var(--ink-3);font-size:12px;}

  .send{display:flex;gap:9px;}
  .send input{flex:1;font:inherit;font-size:13px;padding:11px 13px;border-radius:9px;
    border:1px solid var(--line);outline:none;background:#fff;color:var(--ink);}
  .send input:focus{border-color:#cdb79b;}

  .toast{position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;font-size:13px;letter-spacing:1px;
    padding:13px 24px;border-radius:999px;opacity:0;pointer-events:none;transition:.28s;
    z-index:99;max-width:86vw;text-align:center;}
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:18px 16px 70px;}
    .row{grid-template-columns:1fr;}
    .dialog{padding:22px 18px;max-height:92vh;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <a class="back" href="/">返回首页</a>
      <h1>定制需求</h1>
    </div>
    <div class="right">
      <a href="/clothes">全部服装</a>
      <a href="/wish.jsp">心愿墙</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="bar">
    <div class="tabs" id="tabs">
      <div class="tab on" data-t="mine">我的定制单</div>
      <div class="tab" data-t="all" id="tabAll" style="display:none">全部定制单</div>
    </div>
    <button class="btn" id="btnNew">发起定制</button>
  </div>
  <div class="list" id="list"></div>
</main>

<!-- 新建 -->
<div class="mask" id="maskNew">
  <div class="dialog">
    <div class="dh">
      <h2>说说你想要什么</h2>
      <span class="x" data-close>×</span>
    </div>
    <div class="row">
      <div class="field">
        <label>定制类型</label>
        <select id="fType">
          <option value="2">整体定制（服装＋妆面）</option>
          <option value="1">只要服装定制</option>
        </select>
      </div>
      <div class="field">
        <label>拍摄场景</label>
        <input id="fScene" placeholder="如 毕业写真、古风外景" maxlength="100">
      </div>
    </div>
    <div class="field">
      <label>想要的风格和角色<em>*</em></label>
      <textarea id="fDesc" placeholder="想演谁、什么朝代或年代、发型妆容偏好、有没有参考图，都可以写在这里" maxlength="2000"></textarea>
      <div class="hint">必填。写清楚店员才能给方案。</div>
    </div>
    <div class="row">
      <div class="field">
        <label>预算</label>
        <input id="fBudget" type="number" min="0" step="1" placeholder="可留空">
      </div>
      <div class="field">
        <label>期望完成日期</label>
        <input id="fExpect" type="date">
      </div>
    </div>
    <div class="field">
      <label>关联角色档案</label>
      <select id="fAvatar">
        <option value="">不关联</option>
      </select>
      <div class="hint">关联后店员能直接看到你的围度。</div>
    </div>
    <div class="field">
      <label>参考图</label>
      <div class="ups" id="fUps"></div>
      <input type="file" id="fFile" accept="image/jpeg,image/png,image/webp" hidden>
      <div class="hint">最多 3 张。想演的角色剧照、想要的发型、喜欢的妆面，都可以发。</div>
    </div>
    <div class="acts" style="margin-bottom:0;justify-content:flex-end;">
      <button class="btn ghost" data-close>先不填</button>
      <button class="btn" id="btnSubmit">提交需求</button>
    </div>
  </div>
</div>

<!-- 详情 -->
<div class="mask" id="maskDetail">
  <div class="dialog">
    <div class="dh">
      <h2 id="dTitle">定制单</h2>
      <span class="x" data-close>×</span>
    </div>
    <div class="kv" id="dKv"></div>
    <div class="acts" id="dActs"></div>
    <div style="font-size:12.5px;letter-spacing:1px;color:var(--ink-2);margin-bottom:9px;">沟通记录</div>
    <div class="msgs" id="dMsgs"></div>
    <div class="send">
      <input id="dInput" placeholder="补充一句，或问店员一个问题" maxlength="500">
      <button class="btn sm" id="dSend">发送</button>
    </div>
  </div>
</div>

<!-- 报价 -->
<div class="mask" id="maskQuote">
  <div class="dialog" style="max-width:520px">
    <div class="dh">
      <h2>给方案与报价</h2>
      <span class="x" data-close>×</span>
    </div>
    <div class="field">
      <label>报价<em>*</em></label>
      <input id="qPrice" type="number" min="1" step="1" placeholder="大于 0 的数">
    </div>
    <div class="field">
      <label>方案说明<em>*</em></label>
      <textarea id="qPlan" placeholder="用什么服装、什么妆面、拍几套，写清楚" maxlength="1000"></textarea>
    </div>
    <div class="row">
      <div class="field">
        <label>到店日期</label>
        <input id="qDate" type="date">
      </div>
      <div class="field">
        <label>时段</label>
        <input id="qSlot" placeholder="如 13:00-15:00" maxlength="30">
      </div>
    </div>
    <div class="acts" style="margin-bottom:0;justify-content:flex-end;">
      <button class="btn ghost" data-close>取消</button>
      <button class="btn" id="btnQuote">确定报价</button>
    </div>
  </div>
</div>

<div class="toast" id="toast"></div>

<script>
  const token = localStorage.getItem("yb_token");
  let user = null;
  try{ user = JSON.parse(localStorage.getItem("yb_user") || "null"); }catch(e){}
  if(!token || !user){
    location.replace("/login.jsp");
  }
  const isStaff = user && (user.role === 2 || user.role === 3);
  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "";

  let tab = "mine";
  let list = [];
  let cur = null;

  function headers(){
    return { "Authorization": "Bearer " + token, "Content-Type": "application/json" };
  }
  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
  }
  function dt(v){
    if(!v) return "";
    return String(v).replace("T"," ").slice(0,16);
  }
  let tt = null;
  function toast(m){
    const t = document.getElementById("toast");
    t.textContent = m; t.classList.add("show");
    clearTimeout(tt); tt = setTimeout(() => t.classList.remove("show"), 2400);
  }
  async function api(url, opt){
    const r = await fetch(url, opt).then(x => x.json());
    if(r.code !== 0) throw new Error(r.msg || "操作失败");
    return r.data;
  }

  if(isStaff){
    document.getElementById("tabAll").style.display = "";
    /* 店员进来先看全部待处理的 */
    if(new URLSearchParams(location.search).get("tab") !== "mine"){
      tab = "all";
      document.querySelectorAll(".tab").forEach(x => x.classList.toggle("on", x.dataset.t === "all"));
    }
  }

  function statusCls(s){ return "s" + (s == null ? 0 : s); }

  async function load(){
    const box = document.getElementById("list");
    box.innerHTML = `<div class="empty">正在读取</div>`;
    try{
      const url = (isStaff && tab === "all") ? "/api/custom/all" : "/api/custom/list";
      list = await api(url, { headers: headers() }) || [];
    }catch(e){
      box.innerHTML = `<div class="empty">${esc(e.message)}</div>`;
      return;
    }
    if(!list.length){
      box.innerHTML = `<div class="empty">${tab === "all" ? "还没有顾客提定制需求" : "还没有定制单，点右上角「发起定制」说一句"}</div>`;
      return;
    }
    box.innerHTML = list.map(o => `
      <div class="item" data-id="${o.id}">
        <div class="top">
          <h3>${esc(o.scene || (o.customType === 1 ? "服装定制" : "整体定制"))}</h3>
          <span class="pill ${statusCls(o.status)}">${esc(o.statusName)}</span>
          <span class="no">${esc(o.customNo)}</span>
        </div>
        <div class="desc">${esc(o.styleDesc || "（提交时没写需求）")}</div>
        <div class="foot">
          ${(isStaff && tab === "all") ? `<span>顾客 ${esc(o.username || "—")}</span>` : ""}
          ${o.budget ? `<span>预算 <b>¥${Number(o.budget).toFixed(0)}</b></span>` : ""}
          ${o.quotePrice ? `<span>报价 <b>¥${Number(o.quotePrice).toFixed(0)}</b></span>` : ""}
          ${o.expectDate ? `<span>期望 ${esc(o.expectDate)}</span>` : ""}
          <span>提交于 ${esc(dt(o.createTime))}</span>
        </div>
      </div>`).join("");
    box.querySelectorAll(".item").forEach(el => {
      el.onclick = () => openDetail(el.dataset.id);
    });
  }

  document.querySelectorAll(".tab").forEach(el => {
    el.onclick = () => {
      document.querySelectorAll(".tab").forEach(x => x.classList.remove("on"));
      el.classList.add("on");
      tab = el.dataset.t;
      load();
    };
  });

  async function openDetail(id){
    try{
      const [o, ms] = await Promise.all([
        api("/api/custom/" + id, { headers: headers() }),
        api("/api/custom/" + id + "/messages", { headers: headers() })
      ]);
      cur = o;
      paintDetail(o, ms || []);
      document.getElementById("maskDetail").classList.add("show");
    }catch(e){ toast(e.message); }
  }

  function paintDetail(o, ms){
    document.getElementById("dTitle").textContent = o.scene || "定制单";
    const rows = [
      ["单号", o.customNo],
      ["状态", o.statusName],
      ["类型", o.customType === 1 ? "服装定制" : "整体定制"],
      ["场景", o.scene || "—"],
      ["需求", o.styleDesc || "—"],
      ["预算", o.budget ? "¥" + Number(o.budget).toFixed(0) : "—"],
      ["期望日期", o.expectDate || "—"],
      ["方案", o.planContent || "—"],
      ["报价", o.quotePrice ? "¥" + Number(o.quotePrice).toFixed(0) : "—"],
      ["到店安排", o.orderDate ? (o.orderDate + " " + (o.timeSlot || "")) : "—"]
    ];
    if(isStaff && tab === "all") rows.unshift(["顾客", o.username || "—"]);
    let kvHtml = rows.map(([k, v]) => `<div class="k">${esc(k)}</div><div class="v">${esc(v)}</div>`).join("");
    const refs = o.refImg ? String(o.refImg).split(",").map(s => s.trim()).filter(Boolean) : [];
    if(refs.length){
      kvHtml += `<div class="k">参考图</div><div class="v krefs">`
        + refs.map(u => `<img src="${esc(u)}" alt="">`).join("") + `</div>`;
    }
    document.getElementById("dKv").innerHTML = kvHtml;

    const acts = [];
    if(isStaff){
      if(o.status === 0) acts.push(`<button class="btn sm" data-a="accept">受理这单</button>`);
      if(o.status === 0 || o.status === 1 || o.status === 2)
        acts.push(`<button class="btn sm ghost" data-a="quote">给方案报价</button>`);
      if(o.status === 2) acts.push(`<button class="btn sm" data-a="finish">标记完成</button>`);
    }else{
      if(o.status === 0 || o.status === 1 || o.status === 2)
        acts.push(`<button class="btn sm danger" data-a="cancel">取消这单</button>`);
      if(o.status === 2) acts.push(`<button class="btn sm" data-a="go">照这个方案去预约</button>`);
    }
    const actsBox = document.getElementById("dActs");
    actsBox.innerHTML = acts.join("");
    actsBox.querySelectorAll("button").forEach(b => {
      b.onclick = () => doAct(b.dataset.a, o);
    });

    paintMsgs(ms);
  }

  function paintMsgs(ms){
    const box = document.getElementById("dMsgs");
    if(!ms.length){
      box.innerHTML = `<div class="msg none">还没有留言，有想法直接问</div>`;
      return;
    }
    box.innerHTML = ms.map(m => {
      const mine = isStaff ? (m.senderType === 2) : (m.senderType === 1);
      return `<div class="msg${mine ? " me" : ""}">
        <span class="who">${esc(m.senderName)} · ${esc(dt(m.createTime))}</span>${esc(m.content || "")}
      </div>`;
    }).join("");
    box.scrollTop = box.scrollHeight;
  }

  async function doAct(a, o){
    try{
      if(a === "accept"){
        await api("/api/custom/" + o.id + "/accept", { method: "PUT", headers: headers() });
        toast("已受理，可以接着给方案了");
        document.getElementById("maskDetail").classList.remove("show");
        load();
      }
      if(a === "finish"){
        await api("/api/custom/" + o.id + "/finish", { method: "PUT", headers: headers() });
        toast("已标记完成");
        document.getElementById("maskDetail").classList.remove("show");
        load();
      }
      if(a === "cancel"){
        await api("/api/custom/" + o.id + "/cancel", { method: "PUT", headers: headers() });
        toast("已取消");
        document.getElementById("maskDetail").classList.remove("show");
        load();
      }
      if(a === "quote"){
        document.getElementById("qPrice").value = o.quotePrice || "";
        document.getElementById("qPlan").value = o.planContent || "";
        document.getElementById("qDate").value = o.orderDate || "";
        document.getElementById("qSlot").value = o.timeSlot || "";
        document.getElementById("maskQuote").dataset.id = o.id;
        document.getElementById("maskQuote").classList.add("show");
      }
      if(a === "go"){
        location.href = "/booking.jsp?customId=" + o.id + (o.orderDate ? ("&date=" + o.orderDate) : "") + (o.timeSlot ? ("&slot=" + encodeURIComponent(o.timeSlot)) : "");
      }
    }catch(e){ toast(e.message); }
  }

  document.getElementById("btnQuote").onclick = async () => {
    const box = document.getElementById("maskQuote");
    const id = box.dataset.id;
    const body = {
      price: document.getElementById("qPrice").value.trim(),
      plan: document.getElementById("qPlan").value.trim(),
      orderDate: document.getElementById("qDate").value,
      timeSlot: document.getElementById("qSlot").value.trim()
    };
    try{
      await api("/api/custom/" + id + "/quote", { method: "PUT", headers: headers(), body: JSON.stringify(body) });
      toast("报价已发出");
      box.classList.remove("show");
      document.getElementById("maskDetail").classList.remove("show");
      load();
    }catch(e){ toast(e.message); }
  };

  document.getElementById("dSend").onclick = sendMsg;
  document.getElementById("dInput").onkeydown = e => {
    if(e.key === "Enter"){ e.preventDefault(); sendMsg(); }
  };
  async function sendMsg(){
    if(!cur) return;
    const inp = document.getElementById("dInput");
    const content = inp.value.trim();
    if(!content){ toast("说点什么再发"); return; }
    try{
      await api("/api/custom/" + cur.id + "/messages", {
        method: "POST", headers: headers(), body: JSON.stringify({ content: content })
      });
      inp.value = "";
      const ms = await api("/api/custom/" + cur.id + "/messages", { headers: headers() });
      paintMsgs(ms || []);
    }catch(e){ toast(e.message); }
  }

  document.getElementById("btnNew").onclick = async () => {
    refUrls = [];
    paintUps();
    document.getElementById("maskNew").classList.add("show");
    try{
      const avs = await api("/api/avatar/list", { headers: headers() }) || [];
      const sel = document.getElementById("fAvatar");
      sel.innerHTML = `<option value="">不关联</option>` +
        avs.map(a => `<option value="${a.id}">${esc(a.avatarName)}${a.styleTag ? "（" + esc(a.styleTag) + "）" : ""}</option>`).join("");
    }catch(e){}
  };

  /* 参考图上传 */
  let refUrls = [];

  function paintUps(){
    const box = document.getElementById("fUps");
    if(!box) return;
    box.innerHTML = refUrls.map((u, i) =>
      `<span class="up"><img src="${esc(u)}" alt=""><b data-del="${i}">×</b></span>`).join("")
      + (refUrls.length < 3 ? `<span class="upadd" id="upAdd">＋</span>` : "");
    box.querySelectorAll("[data-del]").forEach(b => {
      b.onclick = () => { refUrls.splice(Number(b.dataset.del), 1); paintUps(); };
    });
    const add = document.getElementById("upAdd");
    if(add){ add.onclick = () => document.getElementById("fFile").click(); }
  }

  async function uploadOne(file){
    const fd = new FormData();
    fd.append("file", file);
    const r = await fetch("/api/upload", {
      method: "POST",
      headers: { "Authorization": "Bearer " + token },
      body: fd
    }).then(x => x.json());
    if(r.code !== 0) throw new Error(r.msg || "传不上去，换一张试试");
    return r.data.url;
  }

  document.getElementById("fFile").onchange = async e => {
    const f = e.target.files[0];
    e.target.value = "";
    if(!f) return;
    const add = document.getElementById("upAdd");
    if(add){ add.classList.add("busy"); add.textContent = "上传中"; }
    try{
      const url = await uploadOne(f);
      refUrls.push(url);
    }catch(err){
      toast(err.message);
    }
    paintUps();
  };

  document.getElementById("btnSubmit").onclick = async () => {
    const desc = document.getElementById("fDesc").value.trim();
    if(!desc){ toast("写一句想要什么风格，不然店员没法给方案"); return; }
    const body = {
      customType: Number(document.getElementById("fType").value),
      scene: document.getElementById("fScene").value.trim(),
      styleDesc: desc,
      budget: document.getElementById("fBudget").value.trim() || null,
      expectDate: document.getElementById("fExpect").value || null,
      avatarId: document.getElementById("fAvatar").value || null,
      refImg: refUrls.length ? refUrls.join(",") : null
    };
    try{
      await api("/api/custom", { method: "POST", headers: headers(), body: JSON.stringify(body) });
      toast("需求已提交，店员看完会给你方案");
      document.getElementById("maskNew").classList.remove("show");
      document.getElementById("fDesc").value = "";
      document.getElementById("fScene").value = "";
      document.getElementById("fBudget").value = "";
      document.getElementById("fExpect").value = "";
      refUrls = [];
      paintUps();
      if(tab !== "mine"){
        tab = "mine";
        document.querySelectorAll(".tab").forEach(x => x.classList.toggle("on", x.dataset.t === "mine"));
      }
      load();
    }catch(e){ toast(e.message); }
  };

  document.querySelectorAll("[data-close]").forEach(el => {
    el.onclick = () => el.closest(".mask").classList.remove("show");
  });
  document.querySelectorAll(".mask").forEach(m => {
    m.onclick = e => { if(e.target === m) m.classList.remove("show"); };
  });

  (async function init(){
    await load();
    const q = new URLSearchParams(location.search);
    const id = q.get("id");
    if(id){ openDetail(id); }
    if(q.get("new") === "1"){ document.getElementById("btnNew").click(); }
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
