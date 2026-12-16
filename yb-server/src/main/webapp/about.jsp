<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>关于彼雅 · 彼雅妆造</title>
<link rel="stylesheet" href="/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--card:#fffdfa;
    --gold:#a8815a;--gold-d:#8c6844;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  body{margin:0;background:var(--bg);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    -webkit-font-smoothing:antialiased;line-height:1.85;}
  header{position:sticky;top:0;z-index:20;background:rgba(250,247,241,.92);
    backdrop-filter:blur(12px);border-bottom:1px solid var(--line);}
  .nav{max-width:820px;margin:0 auto;padding:0 24px;height:66px;
    display:flex;align-items:center;justify-content:space-between;gap:16px;}
  .nav .left{display:flex;align-items:center;gap:14px;}
  .nav .back{font-size:13px;color:var(--ink-2);text-decoration:none;}
  .nav h1{margin:0;font-size:16px;font-weight:600;letter-spacing:3px;}
  .nav .right{display:flex;gap:14px;font-size:12.5px;}
  .nav .right a{color:var(--ink-2);text-decoration:none;}

  main{max-width:820px;margin:0 auto;padding:44px 24px 90px;}
  section{margin-bottom:52px;}
  h2{margin:0 0 16px;font-size:20px;letter-spacing:3px;
    padding-bottom:12px;border-bottom:1px solid var(--line);}
  p{margin:0 0 14px;font-size:14px;color:var(--ink-2);}
  .lede{font-size:16px;color:var(--ink);letter-spacing:.5px;line-height:2;}
  .facts{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:14px;margin:22px 0 0;}
  .fact{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px 18px;}
  .fact .k{font-size:11.5px;letter-spacing:1.5px;color:var(--ink-3);margin-bottom:6px;}
  .fact .v{font-size:14px;color:var(--ink);}

  .qa{border-bottom:1px dashed var(--line);padding:16px 0;}
  .qa:last-child{border-bottom:none;}
  .qa .q{font-size:14.5px;color:var(--ink);margin-bottom:7px;letter-spacing:.5px;}
  .qa .a{font-size:13.5px;color:var(--ink-2);}
  .qa .q::before{content:"问";display:inline-block;width:20px;height:20px;line-height:20px;
    text-align:center;font-size:11px;border-radius:50%;background:#f2e7d8;color:var(--gold-d);
    margin-right:9px;vertical-align:1px;}

  .contact{display:flex;flex-direction:column;gap:10px;font-size:14px;color:var(--ink-2);}
  .contact b{color:var(--ink);font-weight:600;letter-spacing:.5px;display:inline-block;min-width:76px;}

  .more{display:flex;gap:12px;flex-wrap:wrap;margin-top:26px;}
  .btn{font:inherit;font-size:13.5px;letter-spacing:2px;padding:12px 26px;border-radius:11px;
    border:1px solid var(--ink);background:var(--ink);color:#f8f4ec;text-decoration:none;transition:.2s;}
  .btn:hover{background:#4a3d31;border-color:#4a3d31;}
  .btn.ghost{background:#fff;color:var(--ink-2);border-color:var(--line);}
  .btn.ghost:hover{border-color:var(--gold);color:var(--ink);}

  @media (max-width:600px){
    .nav{padding:0 16px;height:60px;}
    main{padding:30px 16px 70px;}
    h2{font-size:18px;}
  }
</style>
</head>
<body>

<header>
  <div class="nav">
    <div class="left">
      <a class="back" href="/">返回首页</a>
      <h1>关于彼雅</h1>
    </div>
    <div class="right">
      <a href="/clothes">全部服装</a>
      <a href="/wish.jsp">心愿墙</a>
    </div>
  </div>
</header>

<main>
  <section id="intro">
    <p class="lede">彼雅妆造在长沙，只做一件事：把你要演的那个角色，从衣服到脸都配齐。</p>
    <p>汉服、旗袍、轻婚纱三类服装，配古风、港风、日常等妆面。我们不做流水线的婚礼化妆，也不只租衣服。你先说想演谁——朝代、人物、年代、或者一张剧照，妆造师按角色档案给你配服装、发型和妆面，一套下来直接能上镜。</p>
    <p>每个顾客可以建自己的角色档案，把身高、三围、风格偏好和避雷要求记下来。下次再来，不用重新解释一遍。</p>
    <div class="facts">
      <div class="fact"><div class="k">营业方式</div><div class="v">预约制，按日期和时段到店</div></div>
      <div class="fact"><div class="k">单次时长</div><div class="v">妆面 90 分钟起，含妆造设计</div></div>
      <div class="fact"><div class="k">服装费用</div><div class="v">按所选套数到店结算</div></div>
      <div class="fact"><div class="k">服务范围</div><div class="v">长沙本地到店，暂不做上门</div></div>
    </div>
  </section>

  <section id="faq">
    <h2>常见问题</h2>

    <div class="qa">
      <div class="q">要提前多久约？</div>
      <div class="a">建议提前三到五天。周末和节假日档期紧，下单页会直接标出哪几个小时已经约走，选了被占的时段系统会提示你换一个。</div>
    </div>

    <div class="qa">
      <div class="q">衣服尺码不合适怎么办？</div>
      <div class="a">每件服装都标了可选尺码。到店先试穿，尺码不合适当场换同类的，不收改衣费。角色档案里填了围度，妆造师会提前备好相近的码。</div>
    </div>

    <div class="qa">
      <div class="q">只约妆面不租衣服可以吗？</div>
      <div class="a">可以。下单时服装和妆面至少选一样，只选妆面也能提交，服装到店再挑。</div>
    </div>

    <div class="qa">
      <div class="q">想要的款式店里没有？</div>
      <div class="a">去「定制需求」提一单，写清想演的角色、朝代或年代、发型妆容偏好，能发参考图就发。店员受理后会给你方案和报价，谈妥了再排到店时间。</div>
    </div>

    <div class="qa">
      <div class="q">约好了临时有事去不了？</div>
      <div class="a">在「我的订单」里取消就行，待审核和已确认的都能自己取消。已经完成的单不能取消，需要联系店里处理。</div>
    </div>

    <div class="qa">
      <div class="q">拍摄是自己拍还是你们拍？</div>
      <div class="a">目前只做妆造和服装，不含摄影。你可以自带摄影师，或者约朋友来拍，店里提供妆造间和外景出门时间。</div>
    </div>
  </section>

  <section id="contact">
    <h2>联系我们</h2>
    <div class="contact">
      <div><b>门店</b>长沙市 · 彼雅妆造工作室（预约后发详细地址）</div>
      <div><b>营业时间</b>每天 09:00 — 20:00，周一上午闭店整理服装</div>
      <div><b>档期咨询</b>下单页可直接看空档；急事请在「心愿墙」留言，店员会回</div>
      <div><b>意见反馈</b>服务哪里不满意，去「心愿墙」选「意见反馈」写给我们，每条都会看</div>
    </div>
    <div class="more">
      <a class="btn" href="/booking.jsp">开始预约</a>
      <a class="btn ghost" href="/wish.jsp">去心愿墙留言</a>
    </div>
  </section>
</main>

<script src="/js/account.js"></script>
</body>
</html>
