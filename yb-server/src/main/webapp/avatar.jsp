<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>角色档案 · 彼雅妆造</title>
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
  .nav{max-width:900px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);cursor:pointer;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .who{font-size:12.5px;color:var(--ink-3);}

  main{max-width:900px;margin:0 auto;padding:26px 24px 80px;}

  .intro{
    display:flex;align-items:flex-end;justify-content:space-between;gap:20px;
    padding-bottom:18px;margin-bottom:22px;border-bottom:1px solid var(--line);
  }
  .intro .txt{max-width:560px;}
  .intro h2{margin:0 0 8px;font-size:18px;font-weight:600;letter-spacing:2px;}
  .intro p{margin:0;font-size:13px;color:var(--ink-2);letter-spacing:.5px;line-height:1.8;}
  .btn-primary{
    flex:0 0 auto;font-family:inherit;
    font-size:13px;letter-spacing:2px;padding:11px 26px;border-radius:999px;
    border:1px solid var(--ink);background:var(--ink);color:#f8f4ec;cursor:pointer;
    transition:.2s;
  }
  .btn-primary:hover{background:#241c14;}

  .card{
    background:var(--card);border:1px solid var(--line);border-radius:14px;
    padding:20px 22px;margin-bottom:14px;transition:.2s;
  }
  .card:hover{border-color:#dccdb8;}
  .card-top{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:12px;}
  .card-top .name{font-size:16px;font-weight:600;letter-spacing:1px;}
  .tags{display:flex;gap:7px;flex-wrap:wrap;}
  .tag{
    font-size:11.5px;letter-spacing:1px;padding:3px 10px;border-radius:999px;
    background:#f4efe6;color:#8c7350;
  }
  .tag.m{background:#eef5ef;color:#2f5340;}
  .row{display:flex;gap:10px;font-size:13px;margin-bottom:8px;}
  .row .k{color:var(--ink-3);flex:0 0 62px;letter-spacing:1px;}
  .row .v{color:var(--ink);flex:1;min-width:0;}
  .row .v.dim{color:var(--ink-2);}
  .measures{display:flex;gap:16px;flex-wrap:wrap;font-size:12.5px;color:var(--ink-2);letter-spacing:.5px;}
  .measures b{color:var(--ink);font-weight:600;}
  .card-foot{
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
    background:rgba(255,255,255,.5);line-height:2;
  }
  .empty a{color:var(--gold);text-decoration:none;cursor:pointer;}

  /* 弹窗 */
  .mask{
    position:fixed;inset:0;background:rgba(51,41,31,.34);z-index:60;
    display:flex;align-items:center;justify-content:center;padding:24px;
    opacity:0;pointer-events:none;transition:.22s;
  }
  .mask.show{opacity:1;pointer-events:auto;}
  .dialog{
    width:100%;max-width:640px;max-height:88vh;overflow-y:auto;
    background:var(--card);border-radius:16px;padding:26px 28px 22px;
    box-shadow:0 30px 60px -30px rgba(51,41,31,.5);
  }
  .dialog h3{margin:0 0 4px;font-size:17px;font-weight:600;letter-spacing:2px;}
  .dialog .sub{margin:0 0 20px;font-size:12.5px;color:var(--ink-3);letter-spacing:.5px;}

  .field{margin-bottom:16px;}
  .field label{display:block;font-size:12.5px;color:var(--ink-2);letter-spacing:1px;margin-bottom:6px;}
  .field label .req{color:var(--red);}
  .field input[type=text],.field input[type=number],.field textarea{
    width:100%;font-family:inherit;font-size:13.5px;color:var(--ink);
    background:#fff;border:1px solid var(--line);border-radius:9px;
    padding:10px 13px;outline:none;transition:.2s;
  }
  .field input:focus,.field textarea:focus{border-color:var(--gold);background:#fffdf9;}
  .field textarea{resize:vertical;min-height:74px;line-height:1.7;}
  .field .hint{font-size:11.5px;color:var(--ink-3);margin-top:5px;letter-spacing:.5px;}

  .seg{display:flex;gap:9px;}
  .seg span{
    flex:1;text-align:center;font-size:12.5px;letter-spacing:1px;
    padding:9px 6px;border-radius:9px;border:1px solid var(--line);
    background:#fff;color:var(--ink-2);cursor:pointer;transition:.2s;
  }
  .seg span.on{background:#f4efe6;border-color:#dccdb8;color:var(--ink);}

  .grid2{display:grid;grid-template-columns:1fr 1fr;gap:12px;}
  .grid2 .field{margin-bottom:0;}
  .mgroup{
    margin-top:6px;padding:16px 16px 4px;border:1px dashed var(--line);
    border-radius:11px;background:rgba(255,255,255,.5);
  }
  .mgroup .t{font-size:12px;color:var(--ink-3);letter-spacing:1px;margin-bottom:12px;}

  .dialog-foot{
    display:flex;justify-content:flex-end;gap:10px;margin-top:22px;
    padding-top:16px;border-top:1px solid var(--line);
  }
  .btn-solid{
    font-family:inherit;font-size:13px;letter-spacing:2px;padding:10px 26px;
    border-radius:999px;border:1px solid var(--ink);background:var(--ink);
    color:#f8f4ec;cursor:pointer;transition:.2s;
  }
  .btn-solid:hover{background:#241c14;}
  .btn-solid:disabled{opacity:.55;cursor:not-allowed;}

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
    .intro{flex-direction:column;align-items:stretch;}
    .btn-primary{width:100%;}
    .grid2{grid-template-columns:1fr;}
    .dialog{padding:22px 18px 18px;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <span class="back" onclick="location.href='/'">返回</span>
      <h1>角色档案</h1>
    </div>
    <div style="display:flex;align-items:center;gap:14px;">
      <a href="/my.jsp" style="font-size:12.5px;color:var(--ink-2);text-decoration:none;">我的订单</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="intro">
    <div class="txt">
      <h2>一次填好，下单直接套用</h2>
      <p>每个角色单独一份档案：体型围度用来配衣服尺码，风格标签用来推妆面，避雷要求写在设定里，店员备料前会先看一遍。一个人可以建多份。</p>
    </div>
    <button class="btn-primary" id="btnNew">新建档案</button>
  </div>
  <div id="list"></div>
</main>

<!-- 新建 / 编辑 -->
<div class="mask" id="mask">
  <div class="dialog">
    <h3 id="dTitle">新建档案</h3>
    <p class="sub" id="dSub">填完保存，下次下单就能直接选这个角色</p>

    <div class="field">
      <label>角色名称 <span class="req">*</span></label>
      <input type="text" id="fName" maxlength="50" placeholder="例如：小林黛玉、民国大小姐">
      <div class="hint">同一个人名下不能有两个同名角色</div>
    </div>

    <div class="field">
      <label>风格标签</label>
      <input type="text" id="fStyle" maxlength="100" placeholder="例如：古风,清冷,书卷气">
      <div class="hint">多个标签用逗号隔开</div>
    </div>

    <div class="field">
      <label>角色设定与避雷要求</label>
      <textarea id="fRemark" maxlength="500" placeholder="想演成什么样、绝对不要什么，例如：要清冷书卷气，不要浓艳；眼妆避免大面积红色"></textarea>
    </div>

    <div class="field">
      <label>角色参考图</label>
      <input type="text" id="fImg" maxlength="255" placeholder="可留空，例如 /img/hanfu1.jpg">
      <div class="hint">有参考图填路径，没有就留空</div>
    </div>

    <div class="field">
      <label>测量方式</label>
      <div class="seg" id="fMeasure">
        <span class="on" data-v="1">自行测量</span>
        <span data-v="2">到店测量</span>
      </div>
      <div class="hint" id="mHint">自行测量至少要填身高、胸围、腰围中的一项；选到店测量可以先不填围度</div>
    </div>

    <div class="mgroup">
      <div class="t">体型围度（单位 cm，填了才用得上）</div>
      <div class="grid2">
        <div class="field"><label>身高</label><input type="number" id="fHeight" min="80" max="250" placeholder="160"></div>
        <div class="field"><label>胸围</label><input type="number" id="fBust" min="40" max="200" placeholder="88"></div>
        <div class="field"><label>腰围</label><input type="number" id="fWaist" min="40" max="200" placeholder="70"></div>
        <div class="field"><label>臀围</label><input type="number" id="fHip" min="40" max="200" placeholder="92"></div>
        <div class="field"><label>肩宽</label><input type="number" id="fShoulder" min="20" max="80" placeholder="38"></div>
        <div class="field"><label>头围</label><input type="number" id="fHead" min="40" max="80" placeholder="56"></div>
        <div class="field"><label>颈围</label><input type="number" id="fNeck" min="20" max="70" placeholder="34"></div>
        <div class="field"><label>上臂围</label><input type="number" id="fUpperArm" min="15" max="70" placeholder="28"></div>
        <div class="field"><label>臂长</label><input type="number" id="fArmLength" min="30" max="100" placeholder="56"></div>
        <div class="field"><label>背长</label><input type="number" id="fBackLength" min="20" max="80" placeholder="38"></div>
      </div>
    </div>

    <div class="dialog-foot">
      <button class="btn" id="btnCancel">取消</button>
      <button class="btn-solid" id="btnSave">保存档案</button>
    </div>
  </div>
</div>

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

  const F = {
    name: "fName", style: "fStyle", remark: "fRemark", img: "fImg",
    height: "fHeight", bust: "fBust", waist: "fWaist", hip: "fHip",
    shoulder: "fShoulder", head: "fHead", neck: "fNeck",
    upperArm: "fUpperArm", armLength: "fArmLength", backLength: "fBackLength"
  };
  const MEASURE_LABEL = ["身高", "胸围", "腰围", "臀围", "肩宽", "头围", "颈围", "上臂围", "臂长", "背长"];
  const MEASURE_KEY = ["height", "bust", "waist", "hip", "shoulder", "head", "neck", "upperArm", "armLength", "backLength"];

  let measureType = 1;
  let editingId = null;

  let toastTimer = null;
  function toast(msg){
    const t = document.getElementById("toast");
    t.textContent = msg;
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.classList.remove("show"), 2400);
  }

  function authHeaders(){
    return { "Authorization": "Bearer " + token, "Content-Type": "application/json" };
  }

  /* ---------- 列表 ---------- */
  async function load(){
    const box = document.getElementById("list");
    box.innerHTML = `<div class="empty">正在读取档案</div>`;
    let res, data;
    try{
      res = await fetch("/api/avatar/list", { headers: authHeaders() });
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
      box.innerHTML = `<div class="empty">${data.msg || "没读到档案"}</div>`;
      return;
    }
    const list = data.data || [];
    if(!list.length){
      box.innerHTML = `<div class="empty">还没有角色档案<br><a id="emptyNew">现在建第一份</a>，之后下单就能直接选角色</div>`;
      const a = document.getElementById("emptyNew");
      if(a){ a.onclick = () => openForm(null); }
      return;
    }
    box.innerHTML = list.map(render).join("");
    box.querySelectorAll("[data-edit]").forEach(btn => {
      const id = Number(btn.dataset.edit);
      btn.onclick = () => openForm(list.find(x => x.id === id));
    });
    box.querySelectorAll("[data-del]").forEach(btn => {
      btn.onclick = () => delAvatar(Number(btn.dataset.del));
    });
  }

  function measureSummary(a){
    const out = [];
    MEASURE_KEY.forEach((k, i) => {
      if(a[k] !== null && a[k] !== undefined && a[k] !== ""){
        out.push(`${MEASURE_LABEL[i]} <b>${a[k]}</b>`);
      }
    });
    return out.length ? out.join(" · ") + " cm" : "";
  }

  function render(a){
    const tags = (a.styleTag || "").split(/[,，]/).map(s => s.trim()).filter(Boolean);
    const ms = measureSummary(a);
    return `
      <div class="card">
        <div class="card-top">
          <span class="name">${esc(a.avatarName)}</span>
          <div class="tags">
            <span class="tag m">${a.measureType === 2 ? "到店测量" : "自行测量"}</span>
            ${tags.map(t => `<span class="tag">${esc(t)}</span>`).join("")}
          </div>
        </div>
        ${ms ? `<div class="measures">${ms}</div>` : `<div class="row"><span class="k">围度</span><span class="v dim">还没填围度，选到店测量也可以先下单</span></div>`}
        ${a.remark ? `<div class="row" style="margin-top:10px"><span class="k">设定</span><span class="v dim">${esc(a.remark)}</span></div>` : ""}
        ${a.avatarImg ? `<div class="row"><span class="k">参考图</span><span class="v dim">${esc(a.avatarImg)}</span></div>` : ""}
        <div class="card-foot">
          <button class="btn" data-edit="${a.id}">修改</button>
          <button class="btn danger" data-del="${a.id}">删除</button>
        </div>
      </div>`;
  }

  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  /* ---------- 表单 ---------- */
  function openForm(a){
    editingId = a ? a.id : null;
    document.getElementById("dTitle").textContent = a ? "修改档案" : "新建档案";
    document.getElementById("dSub").textContent = a
      ? "改完保存，已下单的订单不会跟着变"
      : "填完保存，下次下单就能直接选这个角色";

    document.getElementById(F.name).value = a ? (a.avatarName || "") : "";
    document.getElementById(F.style).value = a ? (a.styleTag || "") : "";
    document.getElementById(F.remark).value = a ? (a.remark || "") : "";
    document.getElementById(F.img).value = a ? (a.avatarImg || "") : "";
    MEASURE_KEY.forEach(k => {
      const el = document.getElementById(F[k]);
      el.value = (a && a[k] !== null && a[k] !== undefined) ? a[k] : "";
    });

    measureType = a && a.measureType === 2 ? 2 : 1;
    paintMeasure();

    document.getElementById("mask").classList.add("show");
    setTimeout(() => document.getElementById(F.name).focus(), 180);
  }

  function paintMeasure(){
    document.querySelectorAll("#fMeasure span").forEach(s => {
      s.classList.toggle("on", Number(s.dataset.v) === measureType);
    });
    document.getElementById("mHint").textContent = measureType === 1
      ? "自行测量至少要填身高、胸围、腰围中的一项"
      : "到店测量可以先不填围度，店员量完替你在后台补";
  }

  document.querySelectorAll("#fMeasure span").forEach(s => {
    s.onclick = () => { measureType = Number(s.dataset.v); paintMeasure(); };
  });

  function closeForm(){
    document.getElementById("mask").classList.remove("show");
  }

  document.getElementById("btnCancel").onclick = closeForm;
  document.getElementById("mask").onclick = e => {
    if(e.target.id === "mask"){ closeForm(); }
  };
  document.getElementById("btnNew").onclick = () => openForm(null);

  function num(key){
    const v = document.getElementById(F[key]).value.trim();
    if(v === ""){ return null; }
    const n = Number(v);
    return isNaN(n) ? null : n;
  }

  let saving = false;
  async function save(){
    if(saving){ return; }
    const name = document.getElementById(F.name).value.trim();
    if(!name){
      toast("先给这个角色起个名字");
      document.getElementById(F.name).focus();
      return;
    }
    const body = {
      avatarName: name,
      styleTag: document.getElementById(F.style).value.trim(),
      remark: document.getElementById(F.remark).value.trim(),
      avatarImg: document.getElementById(F.img).value.trim(),
      measureType: measureType
    };
    MEASURE_KEY.forEach(k => { body[k] = num(k); });

    if(measureType === 1 && body.height === null && body.bust === null && body.waist === null){
      toast("自行测量的档案，至少要填身高、胸围、腰围中的一项");
      return;
    }

    saving = true;
    const btn = document.getElementById("btnSave");
    btn.disabled = true;
    btn.textContent = "保存中";
    try{
      let res, data;
      if(editingId){
        body.id = editingId;
        res = await fetch("/api/avatar", { method: "PUT", headers: authHeaders(), body: JSON.stringify(body) });
        data = await res.json();
      }else{
        res = await fetch("/api/avatar", { method: "POST", headers: authHeaders(), body: JSON.stringify(body) });
        data = await res.json();
      }
      if(res.status === 401){
        localStorage.removeItem(TOKEN_KEY);
        location.href = "/login.jsp";
        return;
      }
      if(data.code !== 0){
        toast(data.msg || "没保存成功");
        return;
      }
      closeForm();
      toast(editingId ? "改好了" : "档案建好了");
      load();
    }catch(e){
      toast("连不上后端");
    }finally{
      saving = false;
      btn.disabled = false;
      btn.textContent = "保存档案";
    }
  }

  document.getElementById("btnSave").onclick = save;

  async function delAvatar(id){
    if(!confirm("确定删掉这份档案吗？档案删了不能恢复，已经下的订单不受影响。")){ return; }
    try{
      const res = await fetch("/api/avatar/" + id, { method: "DELETE", headers: authHeaders() });
      const data = await res.json();
      if(data.code !== 0){
        toast(data.msg || "删不掉");
        return;
      }
      toast("已删除");
      load();
    }catch(e){
      toast("连不上后端");
    }
  }

  document.addEventListener("keydown", e => {
    if(e.key === "Escape"){ closeForm(); }
    if(e.key === "Enter" && (e.ctrlKey || e.metaKey)){ save(); }
  });

  load();

  /* 带 ?new=1 进来直接弹新建，方便从别处引导 */
  if(new URLSearchParams(location.search).get("new") === "1"){
    setTimeout(() => openForm(null), 400);
  }
</script>
<script src="/js/account.js"></script>
</body>
</html>
