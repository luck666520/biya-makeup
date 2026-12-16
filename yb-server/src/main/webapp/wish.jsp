<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>心愿墙 · 彼雅妆造</title>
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
  .nav{max-width:1040px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);text-decoration:none;}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .right{display:flex;align-items:center;gap:14px;font-size:12.5px;}
  .nav .right a{color:var(--ink-2);text-decoration:none;}
  .nav .who{color:var(--ink-3);}

  main{max-width:1040px;margin:0 auto;padding:0 24px 90px;}

  .hero{padding:38px 0 26px;border-bottom:1px solid var(--line);margin-bottom:24px;}
  .hero h2{margin:0 0 10px;font-size:24px;font-weight:600;letter-spacing:5px;}
  .hero p{margin:0;font-size:13px;color:var(--ink-2);letter-spacing:.5px;max-width:620px;line-height:1.9;}

  .bar{display:flex;align-items:center;justify-content:space-between;gap:14px;margin-bottom:20px;flex-wrap:wrap;}
  .tabs{display:flex;gap:8px;}
  .tab{font-size:13px;letter-spacing:1.5px;padding:9px 22px;border-radius:10px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);cursor:pointer;transition:.2s;user-select:none;}
  .tab.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .btn{font:inherit;font-size:13px;letter-spacing:1.5px;padding:10px 22px;border-radius:10px;
    border:1px solid var(--ink);background:var(--ink);color:#f8f4ec;cursor:pointer;transition:.2s;}
  .btn:hover{background:#4a3d31;border-color:#4a3d31;}
  .btn.ghost{background:#fff;color:var(--ink-2);border-color:var(--line);}
  .btn.ghost:hover{border-color:var(--gold);color:var(--ink);background:#fff;}
  .btn.sm{font-size:12px;padding:7px 15px;letter-spacing:1px;}
  .btn.danger{background:#fff;color:var(--red);border-color:#e2c8c1;}

  .wall{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px;}
  .wish{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    padding:19px 21px;display:flex;flex-direction:column;gap:9px;transition:.2s;
  }
  .wish:hover{border-color:#dccdb8;box-shadow:0 18px 32px -30px rgba(51,41,31,.9);}
  .wish .top{display:flex;align-items:center;gap:9px;}
  .wish h3{margin:0;font-size:15px;font-weight:600;letter-spacing:.5px;flex:1;}
  .pill{font-size:11.5px;letter-spacing:.5px;padding:3px 10px;border-radius:999px;white-space:nowrap;}
  .p-wait{background:#fdf1e3;color:#a5732c;}
  .p-done{background:#eaf3ea;color:#4a7a4a;}
  .p-type{background:#f4efe6;color:#8c7350;}
  .wish .body{font-size:13px;color:var(--ink-2);line-height:1.85;white-space:pre-wrap;word-break:break-word;}
  .wish .wimg{width:100%;max-height:220px;object-fit:cover;border-radius:9px;
    border:1px solid var(--line);background:#f4efe6;display:block;}
  .wish .meta{font-size:11.5px;color:var(--ink-3);display:flex;gap:12px;flex-wrap:wrap;margin-top:auto;padding-top:9px;}
  .reply{
    font-size:12.8px;line-height:1.8;color:#5c4a33;background:#f6efe2;
    border-left:2px solid var(--gold);border-radius:0 9px 9px 0;
    padding:10px 13px;white-space:pre-wrap;word-break:break-word;
  }
  .reply b{display:block;font-size:11.5px;color:var(--gold-d);letter-spacing:.5px;margin-bottom:3px;font-weight:600;}
  .wops{display:flex;gap:8px;flex-wrap:wrap;}

  .empty{grid-column:1/-1;border:1px dashed var(--line);border-radius:14px;padding:70px 20px;
    text-align:center;color:var(--ink-3);font-size:13px;letter-spacing:1px;background:rgba(255,255,255,.5);}

  .mask{position:fixed;inset:0;background:rgba(41,32,23,.42);z-index:50;
    display:flex;align-items:center;justify-content:center;padding:24px;
    opacity:0;pointer-events:none;transition:.24s;}
  .mask.show{opacity:1;pointer-events:auto;}
  .dialog{width:100%;max-width:560px;max-height:88vh;overflow:auto;
    background:var(--card);border-radius:16px;padding:26px 28px;
    box-shadow:0 40px 80px -50px rgba(41,32,23,.9);transform:translateY(14px);transition:.24s;}
  .mask.show .dialog{transform:translateY(0);}
  .dialog .dh{display:flex;align-items:flex-start;justify-content:space-between;gap:14px;margin-bottom:18px;}
  .dialog h2{margin:0;font-size:17px;font-weight:600;letter-spacing:2px;}
  .dialog .x{font-size:22px;line-height:1;color:var(--ink-3);cursor:pointer;user-select:none;padding:0 4px;}
  .dialog .x:hover{color:var(--ink);}
  .field{margin-bottom:16px;}
  .field > label{display:block;font-size:12.5px;letter-spacing:1px;color:var(--ink-2);margin-bottom:7px;}
  .field > label em{font-style:normal;color:var(--red);margin-left:3px;}
  .field input,.field textarea,.field select{width:100%;font:inherit;font-size:13.5px;color:var(--ink);
    padding:11px 13px;border-radius:9px;border:1px solid var(--line);background:#fff;outline:none;transition:.2s;}
  .field textarea{resize:vertical;min-height:110px;line-height:1.7;}
  .field input:focus,.field textarea:focus,.field select:focus{border-color:#cdb79b;}
  .ups{display:flex;gap:10px;flex-wrap:wrap;align-items:center;}
  .up{position:relative;width:74px;height:74px;border-radius:9px;overflow:hidden;
    border:1px solid var(--line);background:#f4efe6;}
  .up img{width:100%;height:100%;object-fit:cover;display:block;}
  .up b{position:absolute;top:3px;right:3px;width:18px;height:18px;border-radius:50%;
    background:rgba(51,41,31,.72);color:#fff;font-size:12px;line-height:18px;text-align:center;
    cursor:pointer;font-weight:400;font-style:normal;}
  .up b:hover{background:rgba(180,83,63,.9);}
  .upadd{width:74px;height:74px;border-radius:9px;border:1px dashed var(--line-2);
    display:flex;align-items:center;justify-content:center;color:var(--ink-3);
    font-size:20px;cursor:pointer;transition:.2s;background:#fff;}
  .upadd:hover{border-color:var(--gold);color:var(--gold);}
  .upadd.busy{font-size:11.5px;letter-spacing:1px;}
  .acts{display:flex;gap:10px;justify-content:flex-end;}

  .toast{position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;font-size:13px;letter-spacing:1px;
    padding:13px 24px;border-radius:999px;opacity:0;pointer-events:none;transition:.28s;
    z-index:99;max-width:86vw;text-align:center;}
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:0 16px 70px;}
    .hero{padding:28px 0 20px;}
    .hero h2{font-size:20px;letter-spacing:3px;}
    .wall{grid-template-columns:1fr;}
    .dialog{padding:22px 18px;max-height:92vh;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <a class="back" href="/">返回首页</a>
      <h1>心愿墙</h1>
    </div>
    <div class="right">
      <a href="/clothes">全部服装</a>
      <a href="/custom.jsp">定制需求</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="hero">
    <h2>想穿什么，先说一声</h2>
    <p>想约的款式店里没有、某套衣服想再来一次、哪儿做得不够好，都可以写在这儿。店员会一条条看，回应了会出现在卡片下面。</p>
  </div>

  <div class="bar">
    <div class="tabs" id="tabs">
      <div class="tab on" data-t="1">大家的心愿</div>
      <div class="tab" data-t="2">意见反馈</div>
      <div class="tab" data-t="all">全部</div>
    </div>
    <button class="btn" id="btnNew">写一条</button>
  </div>

  <div class="wall" id="wall"></div>
</main>

<div class="mask" id="maskNew">
  <div class="dialog">
    <div class="dh">
      <h2>写一条</h2>
      <span class="x" data-close>×</span>
    </div>
    <div class="field">
      <label>类型</label>
      <select id="fType">
        <option value="1">心愿（想要什么）</option>
        <option value="2">意见反馈（哪里不好）</option>
      </select>
    </div>
    <div class="field">
      <label>标题<em>*</em></label>
      <input id="fTitle" maxlength="100" placeholder="一句话说清楚，如 希望多上几套明制汉服">
    </div>
    <div class="field">
      <label>具体说说<em>*</em></label>
      <textarea id="fContent" maxlength="2000" placeholder="想约的款式、场合、时间，或者具体哪里不满意"></textarea>
    </div>
    <div class="field">
      <label>配一张图</label>
      <div class="ups" id="fUps"></div>
      <input type="file" id="fFile" accept="image/jpeg,image/png,image/webp" hidden>
      <div class="hint">可选。想约的款式截图发上来，店员一眼就懂。</div>
    </div>
    <div class="acts">
      <button class="btn ghost" data-close>算了</button>
      <button class="btn" id="btnSubmit">发到墙上</button>
    </div>
  </div>
</div>

<div class="mask" id="maskReply">
  <div class="dialog" style="max-width:520px">
    <div class="dh">
      <h2>回应这条</h2>
      <span class="x" data-close>×</span>
    </div>
    <div class="field">
      <label>回复内容<em>*</em></label>
      <textarea id="rText" maxlength="1000" placeholder="什么时候能安排、怎么处理，说具体点"></textarea>
    </div>
    <div class="acts">
      <button class="btn ghost" data-close>取消</button>
      <button class="btn" id="btnReply">回应</button>
    </div>
  </div>
</div>

<div class="toast" id="toast"></div>

<script>
  const token = localStorage.getItem("yb_token");
  let user = null;
  try{ user = JSON.parse(localStorage.getItem("yb_user") || "null"); }catch(e){}
  const isStaff = user && (user.role === 2 || user.role === 3);
  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "未登录";

  let tab = "1";
  let list = [];

  function headers(){
    const h = { "Content-Type": "application/json" };
    if(token) h["Authorization"] = "Bearer " + token;
    return h;
  }
  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
  }
  function dt(v){ return v ? String(v).replace("T"," ").slice(0,16) : ""; }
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

  async function load(){
    const box = document.getElementById("wall");
    box.innerHTML = `<div class="empty">正在读取</div>`;
    const url = "/api/wish/wall" + (tab === "all" ? "" : ("?type=" + tab));
    try{
      list = await api(url, { headers: headers() }) || [];
    }catch(e){
      box.innerHTML = `<div class="empty">${esc(e.message)}</div>`;
      return;
    }
    if(!list.length){
      box.innerHTML = `<div class="empty">${tab === "2" ? "还没有人提意见" : "墙上还空着，写第一条吧"}</div>`;
      return;
    }
    box.innerHTML = list.map(w => {
      const mine = user && w.userId === user.id;
      const ops = [];
      if(isStaff && w.status === 0) ops.push(`<button class="btn sm" data-r="${w.id}">回应</button>`);
      if(mine && w.status === 0) ops.push(`<button class="btn sm danger" data-d="${w.id}">撤回</button>`);
      return `
        <div class="wish">
          <div class="top">
            <h3>${esc(w.title)}</h3>
            <span class="pill p-type">${w.type === 2 ? "意见" : "心愿"}</span>
            <span class="pill ${w.status === 1 ? "p-done" : "p-wait"}">${esc(w.statusName)}</span>
          </div>
          <div class="body">${esc(w.content)}</div>
          ${w.imgUrl ? `<img class="wimg" src="${esc(w.imgUrl)}" alt="" loading="lazy">` : ""}
          ${w.reply ? `<div class="reply"><b>店员回应</b>${esc(w.reply)}</div>` : ""}
          ${ops.length ? `<div class="wops">${ops.join("")}</div>` : ""}
          <div class="meta">
            <span>${esc(w.username || "顾客")}</span>
            <span>${esc(dt(w.createTime))}</span>
          </div>
        </div>`;
    }).join("");

    box.querySelectorAll("[data-r]").forEach(b => {
      b.onclick = () => {
        document.getElementById("rText").value = "";
        document.getElementById("maskReply").dataset.id = b.dataset.r;
        document.getElementById("maskReply").classList.add("show");
      };
    });
    box.querySelectorAll("[data-d]").forEach(b => {
      b.onclick = async () => {
        try{
          await api("/api/wish/" + b.dataset.d, { method: "DELETE", headers: headers() });
          toast("已撤回");
          load();
        }catch(e){ toast(e.message); }
      };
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

  document.getElementById("btnNew").onclick = () => {
    if(!token){ toast("先登录再写心愿"); setTimeout(() => location.href = "/login.jsp", 700); return; }
    wishImg = null;
    paintUps();
    document.getElementById("maskNew").classList.add("show");
  };

  /* 配图：一张，可换 */
  let wishImg = null;

  function paintUps(){
    const box = document.getElementById("fUps");
    if(!box) return;
    box.innerHTML = wishImg
      ? `<span class="up"><img src="${esc(wishImg)}" alt=""><b id="upDel">×</b></span>`
      : `<span class="upadd" id="upAdd">＋</span>`;
    const del = document.getElementById("upDel");
    if(del){ del.onclick = () => { wishImg = null; paintUps(); }; }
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
      wishImg = await uploadOne(f);
    }catch(err){
      toast(err.message);
    }
    paintUps();
  };

  document.getElementById("btnSubmit").onclick = async () => {
    const title = document.getElementById("fTitle").value.trim();
    const content = document.getElementById("fContent").value.trim();
    if(!title){ toast("给这条心愿起个标题"); return; }
    if(!content){ toast("多写两句吧，只有标题店员看不懂"); return; }
    try{
      await api("/api/wish", {
        method: "POST", headers: headers(),
        body: JSON.stringify({ type: Number(document.getElementById("fType").value), title: title, content: content, imgUrl: wishImg })
      });
      toast("已经贴上墙了");
      document.getElementById("maskNew").classList.remove("show");
      document.getElementById("fTitle").value = "";
      document.getElementById("fContent").value = "";
      wishImg = null;
      paintUps();
      load();
    }catch(e){ toast(e.message); }
  };

  document.getElementById("btnReply").onclick = async () => {
    const box = document.getElementById("maskReply");
    const text = document.getElementById("rText").value.trim();
    if(!text){ toast("回复不能是空的"); return; }
    try{
      await api("/api/wish/" + box.dataset.id + "/reply", {
        method: "PUT", headers: headers(), body: JSON.stringify({ reply: text })
      });
      toast("已回应");
      box.classList.remove("show");
      load();
    }catch(e){ toast(e.message); }
  };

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

  (async function init(){
    await load();
    if(new URLSearchParams(location.search).get("new") === "1"){
      document.getElementById("btnNew").click();
    }
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
