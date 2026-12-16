<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%-- 妆面列表（JSP 服务端渲染，数据由 MakeupServlet 准备好） --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>妆面 · 彼雅妆造</title>
<link rel="stylesheet" href="${ctx}/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--gold:#a8815a;--gold-d:#8c6844;
  }
  *{box-sizing:border-box;}
  body{
    margin:0;background:var(--bg);color:var(--ink);line-height:1.6;
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
  }
  a{text-decoration:none;color:inherit;}
  .wrap{max-width:1120px;margin:0 auto;padding:0 32px;}
  header{
    position:sticky;top:0;z-index:20;
    background:rgba(250,247,241,.9);backdrop-filter:blur(14px);
    border-bottom:1px solid var(--line);
  }
  .nav{display:flex;align-items:center;justify-content:space-between;height:68px;}
  .logo{font-size:18px;letter-spacing:5px;font-weight:600;}
  .logo em{font-style:normal;font-size:10px;letter-spacing:3px;color:var(--gold);margin-left:10px;}
  .nav-links{display:flex;gap:26px;font-size:13.5px;color:var(--ink-2);}
  .nav-links a:hover{color:var(--gold-d);}
  .page-head{padding:52px 0 26px;border-bottom:1px solid var(--line);}
  .page-head h1{margin:0 0 8px;font-size:27px;letter-spacing:3px;font-weight:600;}
  .page-head p{margin:0;color:var(--ink-3);font-size:13px;letter-spacing:1px;}
  .filters{padding:22px 0 6px;display:flex;flex-wrap:wrap;gap:10px;}
  .filters a.chip{
    display:inline-block;padding:7px 18px;border-radius:999px;
    border:1px solid var(--line);background:#fff;font-size:13px;color:var(--ink-2);transition:.2s;
  }
  .filters a.chip:hover{border-color:#d6c6b0;color:var(--ink);}
  .filters a.chip.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(248px,1fr));gap:22px;padding:26px 0 70px;}
  .card{
    background:#fff;border:1px solid var(--line);border-radius:14px;overflow:hidden;
    display:flex;flex-direction:column;transition:box-shadow .2s,transform .2s;
  }
  .card:hover{box-shadow:0 22px 44px -34px rgba(51,41,31,.6);transform:translateY(-2px);}
  .cover{position:relative;aspect-ratio:4/5;background:#f3ece1;overflow:hidden;}
  .cover img{width:100%;height:100%;object-fit:cover;display:block;}
  .cover .noimg{
    width:100%;height:100%;display:flex;align-items:center;justify-content:center;
    color:var(--ink-3);font-size:12px;letter-spacing:2px;
  }
  .body{padding:16px 18px 18px;display:flex;flex-direction:column;gap:8px;flex:1;}
  .body h3{margin:0;font-size:15.5px;font-weight:600;letter-spacing:1px;}
  .meta{font-size:12.5px;color:var(--ink-3);}
  .tags{display:flex;flex-wrap:wrap;gap:6px;}
  .tags span{font-size:11px;color:var(--gold-d);background:#f7f0e6;border-radius:6px;padding:3px 8px;}
  .price-row{
    margin-top:auto;display:flex;align-items:baseline;justify-content:space-between;
    padding-top:10px;border-top:1px dashed var(--line);
  }
  .price{font-size:19px;color:#8c3f2a;font-weight:600;}
  .price small{font-size:11.5px;color:var(--ink-3);margin-left:4px;font-weight:400;}
  .book{font-size:12.5px;padding:7px 14px;border-radius:999px;background:var(--ink);color:#f9f5ed;}
  .book:hover{background:#4a3d2e;}
  .empty{grid-column:1 / -1;text-align:center;color:var(--ink-3);padding:70px 0;font-size:13.5px;}
  footer{border-top:1px solid var(--line);padding:28px 0;color:var(--ink-3);font-size:12.5px;}
</style>
</head>
<body>

<header>
  <div class="wrap nav">
    <div class="logo">彼雅妆造<em>BIYA STUDIO</em></div>
    <div class="nav-links">
      <a href="${ctx}/index.jsp">首页</a>
      <a href="${ctx}/clothes">服装</a>
      <a href="${ctx}/makeup">妆面</a>
      <c:choose>
        <c:when test="${not empty sessionScope.loginUser}">
          <a href="${ctx}/my.jsp"><c:out value="${sessionScope.loginUser.username}"/></a>
          <a href="${ctx}/logout">退出</a>
        </c:when>
        <c:otherwise>
          <a href="${ctx}/login.jsp">登录</a>
        </c:otherwise>
      </c:choose>
    </div>
  </div>
</header>

<main class="wrap">
  <div class="page-head">
    <h1>妆面</h1>
    <p>共 <fmt:formatNumber value="${totalOnline}" pattern="0"/> 套妆造方案，按服装风格配，时长与价格都写在明面上。</p>
  </div>

  <div class="filters">
    <a class="chip ${empty currentCategoryId ? 'on' : ''}" href="${ctx}/makeup">全部</a>
    <c:forEach items="${categories}" var="cat">
      <a class="chip ${currentCategoryId eq cat.id ? 'on' : ''}"
         href="${ctx}/makeup?categoryId=${cat.id}">
        <c:out value="${cat.categoryName}"/>
      </a>
    </c:forEach>
  </div>

  <div class="grid">
    <c:choose>
      <c:when test="${empty makeupList}">
        <div class="empty">这个分类下还没有上架的妆面</div>
      </c:when>
      <c:otherwise>
        <c:forEach items="${makeupList}" var="m">
          <div class="card">
            <div class="cover">
              <c:choose>
                <c:when test="${not empty m.coverImg}">
                  <img src="${ctx}${m.coverImg}" alt="<c:out value='${m.makeupName}'/>">
                </c:when>
                <c:otherwise>
                  <div class="noimg">暂无封面</div>
                </c:otherwise>
              </c:choose>
            </div>
            <div class="body">
              <h3><c:out value="${m.makeupName}"/></h3>
              <div class="meta">时长约 <c:out value="${m.duration}"/> 分钟</div>
              <c:if test="${not empty m.styleTag}">
                <div class="tags">
                  <c:forTokens items="${m.styleTag}" delims="," var="t">
                    <span><c:out value="${t}"/></span>
                  </c:forTokens>
                </div>
              </c:if>
              <div class="price-row">
                <div class="price">
                  ¥<fmt:formatNumber value="${m.price}" pattern="0"/>
                  <small>/套</small>
                </div>
                <a class="book" href="${ctx}/booking.jsp?makeupId=${m.id}">去预约</a>
              </div>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>
</main>

<footer>
  <div class="wrap">彼雅妆造 · 长沙 · 页面由 JSP + Servlet 在服务端渲染</div>
</footer>

</body>
</html>
