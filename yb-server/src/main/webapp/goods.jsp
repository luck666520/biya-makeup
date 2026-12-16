<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>商品维护 · 彼雅妆造</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--card:#fffdfa;
    --gold:#a8815a;--gold-d:#8c6844;
    --green:#2f5340;--red:#b4533f;--amber:#9a7233;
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
  .nav{max-width:1080px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);cursor:pointer;text-decoration:none;}
  .nav .back:hover{color:var(--ink);}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .right{display:flex;align-items:center;gap:14px;}
  .nav .right a{font-size:12.5px;color:var(--ink-2);text-decoration:none;}
  .nav .right a:hover{color:var(--ink);}
  .nav .who{font-size:12.5px;color:var(--ink-3);}

  main{max-width:1080px;margin:0 auto;padding:24px 24px 80px;}

  .kinds{display:flex;gap:10px;margin-bottom:20px;}
  .kind{
    font-size:14px;letter-spacing:2px;padding:11px 30px;border-radius:11px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;user-select:none;
  }
  .kind.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}

  .toolbar{
    display:flex;align-items:center;justify-content:space-between;gap:16px;
    flex-wrap:wrap;padding-bottom:16px;margin-bottom:20px;border-bottom:1px solid var(--line);
  }
  .cats{display:flex;gap:8px;flex-wrap:wrap;}
  .cat{
    font-size:12.5px;letter-spacing:1px;padding:7px 15px;border-radius:999px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;user-select:none;
  }
  .cat.on{background:#f4efe6;border-color:#dccdb8;color:var(--ink);}
  .acts{display:flex;gap:10px;}
  .btn-primary{
    font-family:inherit;font-size:13px;letter-spacing:2px;padding:10px 24px;
    border-radius:999px;border:1px solid var(--ink);background:var(--ink);
    color:#f8f4ec;cursor:pointer;transition:.2s;
  }
  .btn-primary:hover{background:#241c14;}
  .btn-ghost{
    font-family:inherit;font-size:12.5px;letter-spacing:1px;padding:10px 20px;
    border-radius:999px;border:1px solid var(--line);background:#fff;
    color:var(--ink-2);cursor:pointer;transition:.2s;
  }
  .btn-ghost:hover{border-color:#d3c3ad;color:var(--ink);}

  .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(320px,1fr));gap:16px;}
  .item{
    display:flex;flex-wrap:wrap;gap:16px;background:var(--card);border:1px solid var(--line);
    border-radius:14px;padding:16px;transition:.2s;
  }
  .item:hover{border-color:#dccdb8;}
  .item.off{opacity:.72;}
  .thumb{
    flex:0 0 84px;height:108px;border-radius:10px;overflow:hidden;position:relative;
    background:radial-gradient(circle at 50% 40%,#fdf9f3 0%,#f3e9da 58%,#eadfcc 100%);
  }
  .thumb img{width:100%;height:100%;object-fit:cover;display:block;position:relative;z-index:1;}
  .thumb .ph{
    position:absolute;inset:0;display:flex;align-items:center;justify-content:center;
    font-size:11px;letter-spacing:1px;color:#a08c76;text-align:center;padding:6px;line-height:1.6;
  }
  .body{flex:1;min-width:0;display:flex;flex-direction:column;}
  .body h3{margin:0 0 6px;font-size:15px;font-weight:600;letter-spacing:.5px;}
  .meta{font-size:12px;color:var(--ink-3);letter-spacing:.5px;margin-bottom:8px;}
  .badges{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;}
  .bd{font-size:11px;letter-spacing:.5px;padding:3px 9px;border-radius:999px;white-space:nowrap;}
  .bd.on{background:#eef5ef;color:var(--green);}
  .bd.off{background:#f2f0ec;color:var(--ink-2);}
  .bd.warn{background:#fbf3e4;color:var(--amber);}
  .bd.bad{background:#fbeeeb;color:var(--red);}
  .price{font-size:15px;font-weight:600;color:var(--gold-d);letter-spacing:.5px;}
  .ops{
    display:flex;gap:7px;flex-wrap:wrap;justify-content:flex-end;
    flex:0 0 100%;margin-top:12px;padding-top:11px;
    border-top:1px dashed var(--line);
  }
  .op{
    font-family:inherit;font-size:11.5px;letter-spacing:.5px;padding:6px 13px;
    border-radius:999px;border:1px solid var(--line);background:#fff;color:var(--ink-2);
    cursor:pointer;transition:.2s;
  }
  .op:hover{border-color:#d3c3ad;color:var(--ink);}
  .op.danger:hover{border-color:#e2c2ba;color:var(--red);}

  .empty{
    grid-column:1/-1;padding:70px 20px;text-align:center;
    border:1px dashed var(--line);border-radius:14px;
    color:var(--ink-3);font-size:13px;letter-spacing:1px;
    background:rgba(255,255,255,.5);
  }

  /* 弹窗 */
  .mask{
    position:fixed;inset:0;background:rgba(51,41,31,.34);z-index:60;
    display:flex;align-items:center;justify-content:center;padding:24px;
    opacity:0;pointer-events:none;transition:.22s;
  }
  .mask.show{opacity:1;pointer-events:auto;}
  .dialog{
    width:100%;max-width:620px;max-height:88vh;overflow-y:auto;
    background:var(--card);border-radius:16px;padding:26px 28px 22px;
    box-shadow:0 30px 60px -30px rgba(51,41,31,.5);
  }
  .dialog.narrow{max-width:460px;}
  .dialog h3{margin:0 0 4px;font-size:17px;font-weight:600;letter-spacing:2px;}
  .dialog .sub{margin:0 0 20px;font-size:12.5px;color:var(--ink-3);letter-spacing:.5px;}

  .field{margin-bottom:15px;}
  .field label{display:block;font-size:12.5px;color:var(--ink-2);letter-spacing:1px;margin-bottom:6px;}
  .field label .req{color:var(--red);}
  .field input,.field select,.field textarea{
    width:100%;font-family:inherit;font-size:13.5px;color:var(--ink);
    background:#fff;border:1px solid var(--line);border-radius:9px;
    padding:10px 13px;outline:none;transition:.2s;
  }
  .field input:focus,.field select:focus,.field textarea:focus{border-color:var(--gold);background:#fffdf9;}
  .field textarea{resize:vertical;min-height:70px;line-height:1.7;}
  .field .hint{font-size:11.5px;color:var(--ink-3);margin-top:5px;letter-spacing:.5px;}
  .grid2{display:grid;grid-template-columns:1fr 1fr;gap:12px;}
  .grid2 .field{margin-bottom:0;}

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
  .btn-plain{
    font-family:inherit;font-size:12.5px;letter-spacing:1px;padding:10px 22px;
    border-radius:999px;border:1px solid var(--line);background:#fff;color:var(--ink-2);cursor:pointer;
  }

  .catline{
    display:flex;align-items:center;justify-content:space-between;gap:10px;
    padding:9px 0;border-bottom:1px dashed var(--line);
  }
  .catline:last-child{border-bottom:none;}
  .catline .n{font-size:13px;letter-spacing:1px;}
  .catline .n span{color:var(--ink-3);font-size:11.5px;margin-left:8px;}
  .catline .o{display:flex;gap:6px;}
  .catline .o button{
    font-family:inherit;font-size:11.5px;padding:5px 12px;border-radius:999px;
    border:1px solid var(--line);background:#fff;color:var(--ink-2);cursor:pointer;
  }
  .catline .o button:hover{border-color:#d3c3ad;color:var(--ink);}

  .toast{
    position:fixed;left:50%;bottom:40px;transform:translate(-50%,16px);
    background:rgba(51,41,31,.95);color:#f8f4ec;
    font-size:13px;letter-spacing:1px;padding:13px 24px;border-radius:999px;
    opacity:0;pointer-events:none;transition:.28s;z-index:99;max-width:86vw;text-align:center;
  }
  .toast.show{opacity:1;transform:translate(-50%,0);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:18px 16px 60px;}
    .grid{grid-template-columns:1fr;}
    .grid2{grid-template-columns:1fr;}
    .dialog{padding:22px 18px 18px;}
    .kind{padding:10px 20px;}
  }

  /* 图片上传 */
  .upcover{position:relative;width:132px;height:165px;border-radius:12px;border:1px dashed #ddd2c2;background:#faf7f2;display:flex;align-items:center;justify-content:center;overflow:hidden;cursor:pointer;transition:.18s;}
  .upcover:hover{border-color:#b08d57;background:#fdfaf4;}
  .upcover img{display:none;width:100%;height:100%;object-fit:cover;}
  .upcover.has img{display:block;}
  .upcover.has .upcover-ph{display:none;}
  .upcover-ph{display:flex;flex-direction:column;align-items:center;gap:7px;color:#a89a8a;font-size:12px;letter-spacing:.5px;}
  .upico{font-size:26px;line-height:1;font-weight:200;}
  .updel{position:absolute;top:6px;right:6px;width:22px;height:22px;border:none;border-radius:50%;background:rgba(30,24,18,.55);color:#fff;font-size:14px;line-height:1;display:none;cursor:pointer;}
  .upcover.has .updel{display:block;}
  .upcover.busy::after{content:"上传中";position:absolute;inset:0;display:flex;align-items:center;justify-content:center;background:rgba(250,247,242,.86);font-size:12px;color:#8a7b6c;}
  .uplist{display:flex;flex-wrap:wrap;gap:8px;}
  .upitem{position:relative;width:74px;height:92px;border-radius:9px;overflow:hidden;border:1px solid #e8e1d7;background:#faf7f2;}
  .upitem img{width:100%;height:100%;object-fit:cover;display:block;}
  .upitem .x{position:absolute;top:3px;right:3px;width:18px;height:18px;border:none;border-radius:50%;background:rgba(30,24,18,.55);color:#fff;font-size:12px;line-height:1;cursor:pointer;}
  .upadd{width:74px;height:92px;border-radius:9px;border:1px dashed #ddd2c2;background:#faf7f2;color:#a89a8a;font-size:22px;font-weight:200;cursor:pointer;transition:.18s;}
  .upadd:hover{border-color:#b08d57;color:#b08d57;}
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <a class="back" href="/admin.jsp">返回后台</a>
      <h1>商品维护</h1>
    </div>
    <div class="right">
      <a href="/">首页</a>
      <span class="who" id="who"></span>
    </div>
  </div>
</header>

<main>
  <div class="kinds">
    <div class="kind on" data-kind="clothes">服装</div>
    <div class="kind" data-kind="makeup">妆面套餐</div>
  </div>

  <div class="toolbar">
    <div class="cats" id="cats"></div>
    <div class="acts">
      <button class="btn-ghost" id="btnCats">分类管理</button>
      <button class="btn-primary" id="btnNew">新增</button>
    </div>
  </div>

  <div class="grid" id="grid"></div>
</main>

<!-- 商品表单 -->
<div class="mask" id="mask">
  <div class="dialog">
    <h3 id="dTitle">新增服装</h3>
    <p class="sub" id="dSub"></p>

    <div class="field">
      <label id="lbName">服装名称 <span class="req">*</span></label>
      <input type="text" id="fName" maxlength="100" placeholder="例如：明制交领襦裙">
    </div>

    <div class="field">
      <label>所属分类 <span class="req">*</span></label>
      <select id="fCat"></select>
    </div>

    <div class="field">
      <label>封面图</label>
      <div class="upcover" id="upCover">
        <div class="upcover-ph">
          <span class="upico">+</span>
          <span>点这里选图</span>
        </div>
        <img id="coverPrev" alt="">
        <button class="updel" id="coverDel" type="button" title="移除封面">×</button>
      </div>
      <input type="hidden" id="fCover">
      <div class="hint">从电脑里直接选，jpg / png / webp，单张不超过 5MB。没封面不能上架。</div>
    </div>

    <div class="field">
      <label>详情图</label>
      <div class="uplist" id="upList"></div>
      <input type="hidden" id="fImgs">
      <div class="hint">可以传多张，顾客在列表页点开详情能翻看，最多 6 张。</div>
    </div>

    <div class="grid2" id="rowClothes">
      <div class="field">
        <label>尺码</label>
        <input type="text" id="fSize" maxlength="60" placeholder="S/M/L">
      </div>
      <div class="field">
        <label>租用价（元） <span class="req">*</span></label>
        <input type="number" id="fClothPrice" min="0" step="1" placeholder="168">
      </div>
      <div class="field" style="grid-column:1/-1">
        <label>状态</label>
        <select id="fStatus">
          <option value="0">0 空闲可约</option>
          <option value="1">1 清洗中</option>
          <option value="2">2 维修中</option>
        </select>
      </div>
    </div>

    <div class="grid2" id="rowMakeup">
      <div class="field">
        <label>时长（分钟） <span class="req">*</span></label>
        <input type="number" id="fDuration" min="1" max="600" placeholder="90">
      </div>
      <div class="field">
        <label>价格（元） <span class="req">*</span></label>
        <input type="number" id="fPrice" min="0" step="1" placeholder="368">
      </div>
    </div>

    <div class="field" style="margin-top:15px">
      <label>风格标签</label>
      <input type="text" id="fStyle" maxlength="100" placeholder="古风,清冷">
    </div>

    <div class="field">
      <label>描述</label>
      <textarea id="fDesc" maxlength="500" placeholder="面料、适用场合、注意事项"></textarea>
    </div>

    <div class="dialog-foot">
      <button class="btn-plain" id="btnCancel">取消</button>
      <button class="btn-solid" id="btnSave">保存</button>
    </div>
  </div>
</div>

<!-- 分类管理 -->
<div class="mask" id="maskCat">
  <div class="dialog narrow">
    <h3>分类管理</h3>
    <p class="sub" id="catSub"></p>
    <div id="catList" style="margin-bottom:18px"></div>
    <div class="field">
      <label>新增分类</label>
      <input type="text" id="fCatName" maxlength="30" placeholder="例如：日常写真">
    </div>
    <div class="dialog-foot">
      <button class="btn-plain" id="btnCatClose">关闭</button>
      <button class="btn-solid" id="btnCatAdd">添加</button>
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

  if(!token){ location.href = "/login.jsp"; }
  document.getElementById("who").textContent = user ? (user.username + " · " + user.roleName) : "";

  const KINDS = {
    clothes: {
      label: "服装",
      list: "/api/clothes/list",
      base: "/api/clothes",
      cat: "/api/clothes/category",
      nameKey: "clothesName",
      hasStatus: true,
      statusText: ["空闲", "清洗中", "维修中"]
    },
    makeup: {
      label: "妆面套餐",
      list: "/api/makeup/list",
      base: "/api/makeup",
      cat: "/api/makeup/category",
      nameKey: "makeupName",
      hasStatus: false
    }
  };

  let kind = "clothes";
  let catFilter = "";
  let cats = [];
  let list = [];
  let editing = null;

  let toastTimer = null;
  function toast(msg){
    const t = document.getElementById("toast");
    t.textContent = msg;
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.classList.remove("show"), 2600);
  }

  function authHeaders(){
    return { "Authorization": "Bearer " + token, "Content-Type": "application/json" };
  }

  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  async function api(url, opt){
    const res = await fetch(url, opt || { headers: authHeaders() });
    if(res.status === 401){
      localStorage.removeItem(TOKEN_KEY);
      location.href = "/login.jsp";
      throw new Error("need login");
    }
    return res.json();
  }

  /* ---------- 图片上传 ---------- */
  const MAX_DETAIL = 6;

  async function doUpload(file){
    const fd = new FormData();
    fd.append("file", file);
    const res = await fetch("/api/upload", {
      method: "POST",
      headers: { "Authorization": "Bearer " + token },
      body: fd
    });
    if(res.status === 401){
      localStorage.removeItem(TOKEN_KEY);
      location.href = "/login.jsp";
      throw new Error("need login");
    }
    if(res.status === 404){ throw new Error("上传接口还没生效，重启后端再试"); }
    let data;
    try{ data = await res.json(); }catch(e){ throw new Error("上传失败，看看后端日志"); }
    if(data.code !== 0){ throw new Error(data.msg || "上传失败"); }
    const d = data.data;
    return typeof d === "string" ? d : (d && d.url ? d.url : "");
  }

  function pickFile(cb){
    const inp = document.createElement("input");
    inp.type = "file";
    inp.accept = "image/jpeg,image/png,image/webp";
    inp.onchange = async () => {
      const f = inp.files && inp.files[0];
      if(!f){ return; }
      if(f.size > 5 * 1024 * 1024){ toast("图片别超过 5MB"); return; }
      const box = document.getElementById("upCover");
      box.classList.add("busy");
      try{
        const url = await doUpload(f);
        if(!url){ toast("没拿到图片地址"); return; }
        cb(url);
      }catch(e){
        if(e.message !== "need login"){ toast(e.message || "上传失败"); }
      }finally{
        box.classList.remove("busy");
      }
    };
    inp.click();
  }

  function paintCover(){
    const v = document.getElementById("fCover").value.trim();
    const box = document.getElementById("upCover");
    const img = document.getElementById("coverPrev");
    if(v){
      box.classList.add("has");
      img.src = v;
    }else{
      box.classList.remove("has");
      img.removeAttribute("src");
    }
  }

  function imgArr(){
    const raw = document.getElementById("fImgs").value.trim();
    return raw ? raw.split(",").map(s => s.trim()).filter(Boolean) : [];
  }

  function paintImgs(){
    const arr = imgArr();
    const el = document.getElementById("upList");
    el.innerHTML = arr.map((u, i) =>
      `<div class="upitem"><img src="${esc(u)}" alt=""><button class="x" data-i="${i}" type="button" title="删除这张">×</button></div>`
    ).join("") + (arr.length < MAX_DETAIL ? `<button class="upadd" id="upAdd" type="button" title="添加详情图">+</button>` : "");

    el.querySelectorAll(".upitem .x").forEach(b => {
      b.onclick = () => {
        const a = imgArr();
        a.splice(Number(b.dataset.i), 1);
        document.getElementById("fImgs").value = a.join(",");
        paintImgs();
      };
    });
    const add = document.getElementById("upAdd");
    if(add){
      add.onclick = () => {
        if(imgArr().length >= MAX_DETAIL){ toast("最多 6 张"); return; }
        pickFile(url => {
          const a = imgArr();
          a.push(url);
          document.getElementById("fImgs").value = a.join(",");
          paintImgs();
        });
      };
    }
  }

  document.getElementById("upCover").onclick = () => {
    pickFile(url => {
      document.getElementById("fCover").value = url;
      paintCover();
    });
  };
  document.getElementById("coverDel").onclick = e => {
    e.stopPropagation();
    document.getElementById("fCover").value = "";
    paintCover();
  };

  /* ---------- 分类 ---------- */
  async function loadCats(){
    const data = await api(KINDS[kind].cat + "/list");
    cats = (data.code === 0 ? data.data : []) || [];
    paintCats();
  }

  function catName(id){
    const c = cats.find(x => x.id === id);
    return c ? c.categoryName : "未分类";
  }

  function paintCats(){
    const el = document.getElementById("cats");
    el.innerHTML = `<span class="cat${catFilter === "" ? " on" : ""}" data-c="">全部</span>` +
      cats.map(c => `<span class="cat${String(catFilter) === String(c.id) ? " on" : ""}" data-c="${c.id}">${esc(c.categoryName)}</span>`).join("");
    el.querySelectorAll(".cat").forEach(x => {
      x.onclick = () => { catFilter = x.dataset.c; paintCats(); loadList(); };
    });
  }

  /* ---------- 列表 ---------- */
  async function loadList(){
    const el = document.getElementById("grid");
    el.innerHTML = `<div class="empty">正在读取</div>`;
    const url = KINDS[kind].list + (catFilter === "" ? "" : ("?categoryId=" + catFilter));
    let data;
    try{
      data = await api(url);
    }catch(e){
      if(e.message === "need login"){ return; }
      el.innerHTML = `<div class="empty">连不上后端，确认服务在运行</div>`;
      return;
    }
    if(data.code !== 0){
      el.innerHTML = `<div class="empty">${esc(data.msg || "没读到数据")}</div>`;
      return;
    }
    list = data.data || [];
    if(!list.length){
      el.innerHTML = `<div class="empty">这个分类下还没有${KINDS[kind].label}，点右上角新增</div>`;
      return;
    }
    el.innerHTML = list.map(render).join("");
    bindOps();
  }

  function render(o){
    const k = KINDS[kind];
    const name = o[k.nameKey] || "";
    const online = o.isOnline === 1;
    const badges = [];
    badges.push(online
      ? `<span class="bd on">已上架</span>`
      : `<span class="bd off">已下架</span>`);
    if(k.hasStatus){
      const s = o.status || 0;
      if(s === 0){ badges.push(`<span class="bd on">空闲</span>`); }
      else if(s === 1){ badges.push(`<span class="bd warn">清洗中</span>`); }
      else { badges.push(`<span class="bd bad">维修中</span>`); }
    }
    const meta = k.hasStatus
      ? [catName(o.categoryId), o.sizeInfo ? "尺码 " + o.sizeInfo : "", o.styleTag || "",
         Number(o.price) > 0 ? "¥" + Number(o.price).toFixed(0) + " / 套" : "未定价"].filter(Boolean).join(" · ")
      : [catName(o.categoryId), (o.duration || 0) + " 分钟", o.styleTag || "",
         Number(o.price) > 0 ? "¥" + Number(o.price).toFixed(0) : "未定价"].filter(Boolean).join(" · ");

    const ops = [
      `<button class="op" data-edit="${o.id}">编辑</button>`,
      `<button class="op" data-online="${o.id}" data-v="${online ? 0 : 1}">${online ? "下架" : "上架"}</button>`
    ];
    if(k.hasStatus && (o.status || 0) === 0){
      ops.push(`<button class="op" data-status="${o.id}" data-v="1">标记清洗</button>`);
    }
    if(k.hasStatus && (o.status || 0) !== 0){
      ops.push(`<button class="op" data-status="${o.id}" data-v="0">恢复空闲</button>`);
    }
    ops.push(`<button class="op danger" data-del="${o.id}">删除</button>`);

    return `
      <div class="item${online ? "" : " off"}">
        <div class="thumb">
          <span class="ph">${esc(catName(o.categoryId))}</span>
          ${o.coverImg ? `<img src="${esc(o.coverImg)}" onerror="this.remove()" alt="">` : ""}
        </div>
        <div class="body">
          <h3>${esc(name)}</h3>
          <div class="meta">${esc(meta)}</div>
          <div class="badges">${badges.join("")}</div>
          ${k.hasStatus ? "" : `<div class="price">¥${Number(o.price || 0).toFixed(0)}</div>`}
        </div>
        <div class="ops">${ops.join("")}</div>
      </div>`;
  }

  function bindOps(){
    const g = document.getElementById("grid");
    g.querySelectorAll("[data-edit]").forEach(b => {
      b.onclick = () => openForm(list.find(x => x.id === Number(b.dataset.edit)));
    });
    g.querySelectorAll("[data-online]").forEach(b => {
      b.onclick = () => changeOnline(Number(b.dataset.online), Number(b.dataset.v));
    });
    g.querySelectorAll("[data-status]").forEach(b => {
      b.onclick = () => changeStatus(Number(b.dataset.status), Number(b.dataset.v));
    });
    g.querySelectorAll("[data-del]").forEach(b => {
      b.onclick = () => removeItem(Number(b.dataset.del));
    });
  }

  async function changeOnline(id, v){
    try{
      const data = await api(KINDS[kind].base + "/" + id + "/online?isOnline=" + v, {
        method: "PUT", headers: authHeaders()
      });
      if(data.code !== 0){ toast(data.msg || "没改成"); return; }
      toast(v === 1 ? "已上架" : "已下架");
      loadList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  }

  async function changeStatus(id, v){
    try{
      const data = await api(KINDS[kind].base + "/" + id + "/status?status=" + v, {
        method: "PUT", headers: authHeaders()
      });
      if(data.code !== 0){ toast(data.msg || "没改成"); return; }
      toast(v === 1 ? "已标记清洗" : "已恢复空闲");
      loadList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  }

  async function removeItem(id){
    const o = list.find(x => x.id === id);
    const nm = o ? (o[KINDS[kind].nameKey] || "") : "";
    if(!confirm(`确定删除「${nm}」吗？还有未完成订单的删不掉，系统会拦下来。`)){ return; }
    try{
      const data = await api(KINDS[kind].base + "/" + id, { method: "DELETE", headers: authHeaders() });
      if(data.code !== 0){ toast(data.msg || "删不掉"); return; }
      toast("已删除");
      loadList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  }

  /* ---------- 商品表单 ---------- */
  function openForm(o){
    editing = o || null;
    const k = KINDS[kind];
    document.getElementById("dTitle").textContent = (o ? "编辑" : "新增") + k.label;
    document.getElementById("dSub").textContent = o
      ? "改完保存，顾客端刷新就能看到"
      : "封面和价格是上架的前提，可以先把资料填全";
    document.getElementById("lbName").innerHTML = k.label.replace("套餐", "") + "名称 <span class=\"req\">*</span>";

    document.getElementById("rowClothes").style.display = k.hasStatus ? "grid" : "none";
    document.getElementById("rowMakeup").style.display = k.hasStatus ? "none" : "grid";

    const sel = document.getElementById("fCat");
    sel.innerHTML = cats.map(c => `<option value="${c.id}">${esc(c.categoryName)}</option>`).join("");

    document.getElementById("fName").value = o ? (o[k.nameKey] || "") : "";
    document.getElementById("fCat").value = o ? String(o.categoryId) : (cats[0] ? String(cats[0].id) : "");
    document.getElementById("fCover").value = o ? (o.coverImg || "") : "";
    document.getElementById("fImgs").value = o ? (o.imgList || "") : "";
    paintCover();
    paintImgs();
    document.getElementById("fStyle").value = o ? (o.styleTag || "") : "";
    document.getElementById("fDesc").value = o ? (o.description || "") : "";
    document.getElementById("fSize").value = o ? (o.sizeInfo || "") : "";
    document.getElementById("fClothPrice").value = o && o.price !== null && o.price !== undefined && Number(o.price) > 0
      ? Number(o.price) : "";
    document.getElementById("fStatus").value = o ? String(o.status || 0) : "0";
    document.getElementById("fDuration").value = o && o.duration ? o.duration : "";
    document.getElementById("fPrice").value = o && o.price !== null && o.price !== undefined ? Number(o.price) : "";

    document.getElementById("mask").classList.add("show");
    setTimeout(() => document.getElementById("fName").focus(), 160);
  }

  function closeForm(){ document.getElementById("mask").classList.remove("show"); }
  document.getElementById("btnCancel").onclick = closeForm;
  document.getElementById("mask").onclick = e => { if(e.target.id === "mask"){ closeForm(); } };
  document.getElementById("btnNew").onclick = () => {
    if(!cats.length){ toast("先建一个分类，再新增商品"); return; }
    openForm(null);
  };

  let saving = false;
  async function save(){
    if(saving){ return; }
    const k = KINDS[kind];
    const name = document.getElementById("fName").value.trim();
    if(!name){ toast("名称不能为空"); return; }
    const catId = document.getElementById("fCat").value;
    if(!catId){ toast("先选一个分类"); return; }

    const body = {
      categoryId: Number(catId),
      coverImg: document.getElementById("fCover").value.trim(),
      imgList: document.getElementById("fImgs").value.trim(),
      styleTag: document.getElementById("fStyle").value.trim(),
      description: document.getElementById("fDesc").value.trim()
    };
    body[k.nameKey] = name;

    if(k.hasStatus){
      body.sizeInfo = document.getElementById("fSize").value.trim();
      body.status = Number(document.getElementById("fStatus").value);
      const cp = document.getElementById("fClothPrice").value.trim();
      if(cp !== "" && Number(cp) < 0){ toast("租用价不能填负数"); return; }
      body.price = cp === "" ? 0 : Number(cp);
      body.isOnline = editing ? (editing.isOnline === 1 ? 1 : 0) : 0;
    }else{
      const d = document.getElementById("fDuration").value.trim();
      const p = document.getElementById("fPrice").value.trim();
      if(d === ""){ toast("时长要填大于 0 的分钟数"); return; }
      if(p === ""){ toast("价格还没填，填好了再上架"); return; }
      body.duration = Number(d);
      body.price = Number(p);
      body.isOnline = editing ? (editing.isOnline === 1 ? 1 : 0) : 0;
    }

    saving = true;
    const btn = document.getElementById("btnSave");
    btn.disabled = true;
    btn.textContent = "保存中";
    try{
      let data;
      if(editing){
        body.id = editing.id;
        data = await api(k.base, { method: "PUT", headers: authHeaders(), body: JSON.stringify(body) });
      }else{
        data = await api(k.base, { method: "POST", headers: authHeaders(), body: JSON.stringify(body) });
      }
      if(data.code !== 0){ toast(data.msg || "没保存成功"); return; }
      closeForm();
      toast(editing ? "改好了" : "新增成功，记得上架");
      loadList();
    }catch(e){
      if(e.message !== "need login"){ toast("连不上后端"); }
    }finally{
      saving = false;
      btn.disabled = false;
      btn.textContent = "保存";
    }
  }
  document.getElementById("btnSave").onclick = save;

  /* ---------- 分类管理 ---------- */
  document.getElementById("btnCats").onclick = () => {
    document.getElementById("catSub").textContent = KINDS[kind].label + "分类，分类下还有商品时不能删";
    paintCatList();
    document.getElementById("maskCat").classList.add("show");
  };
  document.getElementById("btnCatClose").onclick = () => document.getElementById("maskCat").classList.remove("show");
  document.getElementById("maskCat").onclick = e => { if(e.target.id === "maskCat"){ document.getElementById("maskCat").classList.remove("show"); } };

  function paintCatList(){
    const el = document.getElementById("catList");
    if(!cats.length){
      el.innerHTML = `<div style="font-size:12.5px;color:var(--ink-3);padding:12px 0">还没有分类，下面输入一个加上</div>`;
      return;
    }
    el.innerHTML = cats.map(c => `
      <div class="catline">
        <span class="n">${esc(c.categoryName)}<span>id ${c.id}</span></span>
        <span class="o">
          <button data-ren="${c.id}">改名</button>
          <button data-delcat="${c.id}">删除</button>
        </span>
      </div>`).join("");
    el.querySelectorAll("[data-ren]").forEach(b => {
      b.onclick = () => renameCat(Number(b.dataset.ren));
    });
    el.querySelectorAll("[data-delcat]").forEach(b => {
      b.onclick = () => removeCat(Number(b.dataset.delcat));
    });
  }

  async function renameCat(id){
    const c = cats.find(x => x.id === id);
    const v = prompt("新的分类名", c ? c.categoryName : "");
    if(v === null){ return; }
    const nm = v.trim();
    if(!nm){ toast("分类名称不能为空"); return; }
    try{
      const data = await api(KINDS[kind].cat, {
        method: "PUT", headers: authHeaders(),
        body: JSON.stringify({ id: id, categoryName: nm, sort: c ? c.sort : 0 })
      });
      if(data.code !== 0){ toast(data.msg || "没改成"); return; }
      toast("改好了");
      await loadCats(); paintCatList(); loadList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  }

  async function removeCat(id){
    const c = cats.find(x => x.id === id);
    if(!confirm(`删除分类「${c ? c.categoryName : ""}」？分类下还有商品会删不掉。`)){ return; }
    try{
      const data = await api(KINDS[kind].cat + "/" + id, { method: "DELETE", headers: authHeaders() });
      if(data.code !== 0){ toast(data.msg || "删不掉"); return; }
      toast("已删除");
      await loadCats(); paintCatList(); loadList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  }

  document.getElementById("btnCatAdd").onclick = async () => {
    const el = document.getElementById("fCatName");
    const nm = el.value.trim();
    if(!nm){ toast("分类名称不能为空"); return; }
    try{
      const data = await api(KINDS[kind].cat, {
        method: "POST", headers: authHeaders(),
        body: JSON.stringify({ categoryName: nm, sort: 99 })
      });
      if(data.code !== 0){ toast(data.msg || "没加上"); return; }
      el.value = "";
      toast("分类已添加");
      await loadCats(); paintCatList();
    }catch(e){ if(e.message !== "need login"){ toast("连不上后端"); } }
  };

  /* ---------- 切换 ---------- */
  document.querySelectorAll(".kind").forEach(el => {
    el.onclick = async () => {
      document.querySelectorAll(".kind").forEach(x => x.classList.remove("on"));
      el.classList.add("on");
      kind = el.dataset.kind;
      catFilter = "";
      document.getElementById("btnNew").textContent = "新增" + KINDS[kind].label;
      await loadCats();
      loadList();
    };
  });

  document.addEventListener("keydown", e => {
    if(e.key === "Escape"){
      closeForm();
      document.getElementById("maskCat").classList.remove("show");
    }
  });

  (async function init(){
    if(!user || (user.role !== 2 && user.role !== 3)){
      document.getElementById("grid").innerHTML = `<div class="empty">这个页面只有店员和店主能进</div>`;
      return;
    }
    /* 支持 ?kind=makeup 直接落在妆面页签 */
    const kd = new URLSearchParams(location.search).get("kind");
    if(kd && KINDS[kd]){
      kind = kd;
      document.querySelectorAll(".kind").forEach(x => x.classList.toggle("on", x.dataset.kind === kd));
    }
    document.getElementById("btnNew").textContent = "新增" + KINDS[kind].label;
    await loadCats();
    await loadList();
    /* 支持 ?new=1 直接弹出新增表单，?edit=商品id 直接打开某一件 */
    const q = new URLSearchParams(location.search);
    if(q.get("new") === "1" && cats.length){
      openForm(null);
    }else if(q.get("edit")){
      const id = Number(q.get("edit"));
      const hit = list.find(x => x.id === id);
      if(hit){ openForm(hit); }
    }
  })();
</script>
<script src="/js/account.js"></script>
</body>
</html>
