<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  服装列表（JSP 服务端渲染）
  数据由 ClothesServlet 查好放进 request 域，这里只用 JSTL / EL 输出，
  整个页面没有一条 AJAX 请求，HTML 在服务器上拼完再发给浏览器。
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>服装 · 彼雅妆造</title>
<link rel="stylesheet" href="${ctx}/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--gold:#a8815a;--gold-d:#8c6844;
    --green:#2f5340;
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

  .filters{padding:22px 0 6px;display:flex;flex-wrap:wrap;gap:10px;align-items:center;}
  .filters a.chip{
    display:inline-block;padding:7px 18px;border-radius:999px;
    border:1px solid var(--line);background:#fff;font-size:13px;color:var(--ink-2);
    transition:.2s;
  }
  .filters a.chip:hover{border-color:#d6c6b0;color:var(--ink);}
  .filters a.chip.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}
  .filters .count{font-size:12px;color:var(--ink-3);margin-left:6px;}
  .filter-tip{font-size:12.5px;color:var(--ink-3);margin:10px 0 0;}

  .grid{
    display:grid;grid-template-columns:repeat(auto-fill,minmax(248px,1fr));
    gap:22px;padding:26px 0 70px;
  }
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
  .tag-online,.tag-off{
    position:absolute;left:12px;top:12px;
    font-size:11px;letter-spacing:1px;padding:4px 10px;border-radius:999px;
    background:rgba(47,83,64,.9);color:#f3f7f3;
  }
  .body{padding:16px 18px 18px;display:flex;flex-direction:column;gap:8px;flex:1;}
  .body h3{margin:0;font-size:15.5px;font-weight:600;letter-spacing:1px;}
  .meta{font-size:12.5px;color:var(--ink-3);display:flex;flex-wrap:wrap;gap:6px 12px;}
  .tags{display:flex;flex-wrap:wrap;gap:6px;}
  .tags span{
    font-size:11px;color:var(--gold-d);background:#f7f0e6;
    border-radius:6px;padding:3px 8px;letter-spacing:.5px;
  }
  .price-row{
    margin-top:auto;display:flex;align-items:baseline;justify-content:space-between;
    padding-top:10px;border-top:1px dashed var(--line);
  }
  .price{font-size:19px;color:#8c3f2a;font-weight:600;}
  .price small{font-size:11.5px;color:var(--ink-3);margin-left:4px;font-weight:400;}
  .book{
    font-size:12.5px;padding:7px 14px;border-radius:999px;
    background:var(--ink);color:#f9f5ed;letter-spacing:1px;
  }
  .book:hover{background:#4a3d2e;}

  .empty{
    grid-column:1 / -1;text-align:center;color:var(--ink-3);
    padding:70px 0;font-size:13.5px;letter-spacing:1px;
  }

  footer{border-top:1px solid var(--line);padding:28px 0;color:var(--ink-3);font-size:12.5px;}
  .foot-inner{display:flex;justify-content:space-between;flex-wrap:wrap;gap:12px;}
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
    <h1>服装</h1>
    <p>共 <fmt:formatNumber value="${totalOnline}" pattern="0"/> 套在租，按角色与尺码挑，选好后到店试身。</p>
  </div>

  <%-- 分类筛选：链接直接打到 Servlet，由 Servlet 重新查数据再渲染本页 --%>
  <div class="filters">
    <a class="chip ${empty currentCategoryId ? 'on' : ''}" href="${ctx}/clothes">全部</a>
    <c:forEach items="${categories}" var="cat">
      <a class="chip ${currentCategoryId eq cat.id ? 'on' : ''}"
         href="${ctx}/clothes?categoryId=${cat.id}">
        <c:out value="${cat.categoryName}"/>
      </a>
    </c:forEach>
  </div>
  <p class="filter-tip">当前列表共 ${fn:length(clothesList)} 条记录（服务端渲染，查看源码可以直接看到服装名）。</p>

  <div class="grid">
    <c:choose>
      <c:when test="${empty clothesList}">
        <div class="empty">这个分类下还没有上架的服装</div>
      </c:when>
      <c:otherwise>
        <c:forEach items="${clothesList}" var="c" varStatus="st">
          <div class="card">
            <div class="cover">
              <c:choose>
                <c:when test="${not empty c.coverImg}">
                  <img src="${ctx}${c.coverImg}" alt="<c:out value='${c.clothesName}'/>">
                </c:when>
                <c:otherwise>
                  <div class="noimg">暂无封面</div>
                </c:otherwise>
              </c:choose>
              <c:if test="${c.isOnline eq 1}">
                <span class="tag-online">
                  <c:choose>
                    <c:when test="${c.status eq 0}">空闲</c:when>
                    <c:when test="${c.status eq 1}">清洗中</c:when>
                    <c:otherwise>维修中</c:otherwise>
                  </c:choose>
                </span>
              </c:if>
            </div>
            <div class="body">
              <h3><c:out value="${c.clothesName}"/></h3>
              <div class="meta">
                <span>尺码：<c:out value="${empty c.sizeInfo ? '到店量体' : c.sizeInfo}"/></span>
              </div>
              <c:if test="${not empty c.styleTag}">
                <div class="tags">
                  <c:forTokens items="${c.styleTag}" delims="," var="t">
                    <span><c:out value="${t}"/></span>
                  </c:forTokens>
                </div>
              </c:if>
              <div class="price-row">
                <div class="price">
                  ¥<fmt:formatNumber value="${c.price}" pattern="0"/>
                  <small>/套</small>
                </div>
                <a class="book" href="${ctx}/booking.jsp?clothesId=${c.id}">去预约</a>
              </div>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>
</main>

<footer>
  <div class="wrap foot-inner">
    <span>彼雅妆造 · 长沙 · 营业时间 10:00 — 20:00</span>
    <span>页面由 JSP + Servlet 在服务端渲染</span>
  </div>
</footer>

</body>
</html>
