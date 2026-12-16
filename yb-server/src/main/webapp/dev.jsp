<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>彼雅妆造 · 本地开发台</title>
<style>
  :root{
    --ink:#3a332d;
    --ink-2:#7a6d61;
    --line:#e6ded2;
    --bg:#f7f3ec;
    --card:#fffdfa;
    --gold:#a8815a;
    --green:#4f7d5b;
    --gray:#9a9086;
  }
  *{box-sizing:border-box;}
  body{
    margin:0;
    background:var(--bg);
    color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;
  }
  header{
    display:flex;align-items:center;justify-content:space-between;
    gap:16px;flex-wrap:wrap;
    padding:22px 40px;
    border-bottom:1px solid var(--line);
    background:rgba(255,253,250,.9);
    backdrop-filter:blur(6px);
    position:sticky;top:0;z-index:9;
  }
  .brand{display:flex;align-items:baseline;gap:14px;}
  .brand .mark{
    font-size:22px;letter-spacing:6px;font-weight:600;
    color:var(--ink);
  }
  .brand .sub{
    font-size:12px;letter-spacing:2px;color:var(--gold);
    text-transform:uppercase;
  }
  .status{
    display:flex;align-items:center;gap:8px;
    font-size:13px;color:var(--ink-2);
    padding:7px 14px;border:1px solid var(--line);border-radius:999px;
    background:#fff;
  }
  .dot{
    width:7px;height:7px;border-radius:50%;background:var(--gray);
    box-shadow:0 0 0 3px rgba(154,144,134,.16);
    transition:.3s;
  }
  .status.online .dot{background:var(--green);box-shadow:0 0 0 3px rgba(79,125,91,.16);}
  .status.offline .dot{background:#b4533f;box-shadow:0 0 0 3px rgba(180,83,63,.16);}

  main{max-width:1080px;margin:0 auto;padding:48px 40px 80px;}

  .intro h1{
    font-size:28px;font-weight:600;margin:0 0 14px;letter-spacing:1px;
  }
  .intro p{
    margin:0 0 6px;color:var(--ink-2);font-size:14px;line-height:1.9;max-width:640px;
  }
  .rule{height:1px;background:var(--line);margin:36px 0 34px;}

  .group-title{
    display:flex;align-items:center;gap:10px;
    font-size:13px;letter-spacing:3px;color:var(--gold);
    margin:0 0 18px;text-transform:uppercase;
  }
  .group-title::after{
    content:"";flex:1;height:1px;background:var(--line);
  }

  .grid{
    display:grid;gap:14px;
    grid-template-columns:repeat(auto-fill,minmax(320px,1fr));
    margin-bottom:40px;
  }
  .card{
    background:var(--card);
    border:1px solid var(--line);
    border-radius:12px;
    padding:18px 20px 14px;
    transition:transform .18s ease, box-shadow .18s ease, border-color .18s ease;
  }
  .card:hover{
    transform:translateY(-2px);
    box-shadow:0 10px 26px -16px rgba(58,51,45,.4);
    border-color:#d9cdbb;
  }
  .card h3{
    margin:0 0 6px;font-size:15px;font-weight:600;letter-spacing:.5px;
  }
  .card .desc{
    margin:0 0 14px;font-size:12.5px;color:var(--ink-2);line-height:1.8;min-height:22px;
  }
  .links{display:flex;flex-direction:column;gap:8px;}
  .links a{
    display:flex;align-items:center;justify-content:space-between;gap:10px;
    text-decoration:none;
    font-size:12.5px;
    padding:9px 12px;
    border-radius:8px;
    background:#faf6ef;
    border:1px solid transparent;
    transition:.16s;
  }
  .links a:hover{background:#f3ebdd;border-color:#e0d2bd;}
  .links a .m{
    font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;
    font-size:11px;letter-spacing:.5px;color:var(--gold);
    flex:0 0 auto;
  }
  .links a .p{
    flex:1;color:var(--ink-2);
    font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;
    font-size:11.5px;
    overflow:hidden;text-overflow:ellipsis;white-space:nowrap;
  }

  .todo{
    border:1px dashed var(--line);
    border-radius:12px;
    padding:22px 24px;
    background:rgba(255,253,250,.6);
  }
  .todo h3{margin:0 0 14px;font-size:14px;font-weight:600;letter-spacing:1px;}
  .chips{display:flex;flex-wrap:wrap;gap:10px;}
  .chip{
    font-size:12.5px;color:var(--ink-2);
    border:1px solid var(--line);border-radius:999px;
    padding:7px 14px;background:#fff;
  }
  .chip.done{color:var(--green);border-color:#cfe0d4;background:#f3f8f4;}

  footer{
    margin-top:56px;padding-top:22px;
    border-top:1px solid var(--line);
    font-size:12px;color:var(--gray);line-height:1.9;
  }
  footer code{
    font-family:ui-monospace,Menlo,Consolas,monospace;
    background:#f2ece1;padding:2px 6px;border-radius:4px;color:var(--ink-2);
  }
  @media (max-width:600px){
    header{padding:16px 20px;}
    main{padding:32px 20px 60px;}
    .brand .mark{font-size:19px;letter-spacing:4px;}
  }
</style>
</head>
<body>

<header>
  <div class="brand">
    <span class="mark">彼雅妆造</span>
    <span class="sub">Biya Studio</span>
  </div>
  <div class="status" id="status">
    <i class="dot"></i><span id="statusText">正在检测服务</span>
  </div>
</header>

<main>
  <section class="intro">
    <h1>本地开发台</h1>
    <p>后端已运行在 8081 端口。下面列出目前完成的接口，点任意一行会在新标签打开对应的 JSON 数据，可以直接确认结果。</p>
    <p>这个页面只是开发期用的导航，等小程序和后台做出来，根路径会换成正式的顾客首页。</p>
  </section>

  <div class="rule"></div>

  <h2 class="group-title">系统</h2>
  <div class="grid" id="gridSys"></div>

  <h2 class="group-title">角色档案</h2>
  <div class="grid" id="gridAvatar"></div>

  <h2 class="group-title">服装</h2>
  <div class="grid" id="gridClothes"></div>

  <h2 class="group-title">妆面套餐</h2>
  <div class="grid" id="gridMakeup"></div>

  <div class="todo">
    <h3>开发进度</h3>
    <div class="chips">
      <span class="chip done">数据库 13 张表</span>
      <span class="chip done">角色档案</span>
      <span class="chip done">服装与分类</span>
      <span class="chip done">妆面套餐与分类</span>
      <span class="chip">用户登录</span>
      <span class="chip">预约下单与档期校验</span>
      <span class="chip">定制单与留言</span>
      <span class="chip">心愿反馈</span>
      <span class="chip">Vue3 管理后台</span>
      <span class="chip">uni-app 小程序</span>
    </div>
  </div>

  <footer>
    数据库 <code>yb_makeup</code>　·　项目目录 <code>D:\yb</code>　·　后台端口 <code>8081</code><br>
    顾客端与后台正在开发中，当前页面仅用于本地调试。
  </footer>
</main>

<script>
  const groups = {
    gridSys: [
      {
        title: "服务状态",
        desc: "确认后端进程是否正常，返回服务名与服务器时间。",
        links: [{ m: "GET", p: "/api/health" }]
      }
    ],
    gridAvatar: [
      {
        title: "角色档案",
        desc: "一个账号可以建多份档案，记录身形维度和避雷要求，下单时随单保存快照。",
        links: [
          { m: "GET", p: "/api/avatar/list?userId=1" },
          { m: "GET", p: "/api/avatar/1" }
        ]
      }
    ],
    gridClothes: [
      {
        title: "服装分类",
        desc: "汉服、旗袍、轻婚纱、日常写真、港风复古、甜酷辣妹。",
        links: [{ m: "GET", p: "/api/clothes/category/list" }]
      },
      {
        title: "服装列表",
        desc: "顾客端只看上架的；后台可以看全部，包含下架和清洗维修中的。",
        links: [
          { m: "GET", p: "/api/clothes/online" },
          { m: "GET", p: "/api/clothes/list" }
        ]
      }
    ],
    gridMakeup: [
      {
        title: "妆面分类",
        desc: "清透日常、古风氛围、复古港风、写真精致、甜酷创意。",
        links: [{ m: "GET", p: "/api/makeup/category/list" }]
      },
      {
        title: "套餐列表",
        desc: "含标价与预估时长，价格没填或没有封面图的套餐不允许上架。",
        links: [
          { m: "GET", p: "/api/makeup/online" },
          { m: "GET", p: "/api/makeup/list" }
        ]
      }
    ]
  };

  function render(id, cards) {
    const box = document.getElementById(id);
    box.innerHTML = cards.map(c => `
      <div class="card">
        <h3>${c.title}</h3>
        <p class="desc">${c.desc}</p>
        <div class="links">
          ${c.links.map(l => `
            <a href="${l.p}" target="_blank" rel="noopener">
              <span class="m">${l.m}</span>
              <span class="p">${l.p}</span>
            </a>`).join("")}
        </div>
      </div>`).join("");
  }

  Object.keys(groups).forEach(k => render(k, groups[k]));

  const statusBox = document.getElementById("status");
  const statusText = document.getElementById("statusText");
  fetch("/api/health")
    .then(r => r.json())
    .then(d => {
      if (d.code === 0) {
        statusBox.classList.add("online");
        statusText.textContent = "服务运行中 · " + d.data.service;
      } else {
        throw new Error();
      }
    })
    .catch(() => {
      statusBox.classList.add("offline");
      statusText.textContent = "服务未连接";
    });
</script>
</body>
</html>
