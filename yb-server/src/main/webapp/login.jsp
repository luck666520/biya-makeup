<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  登录 / 注册页（JSP + Servlet 写法）
  表单直接 POST 给 LoginServlet(/login) 与 RegisterServlet(/register)，
  校验结果由 Servlet forward 回本页，用 EL 回显错误，不再走前端 fetch。
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>登录 · 彼雅妆造</title>
<link rel="stylesheet" href="${ctx}/css/brand.css">
<style>
  :root{
    --ink:#33291f;--ink-2:#6f6355;--ink-3:#9c9083;
    --line:#e7ded1;--bg:#faf7f1;--gold:#a8815a;--gold-d:#8c6844;
  }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  html,body{overflow-x:hidden;}
  body{
    margin:0;min-height:100vh;
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei","Segoe UI",sans-serif;
    color:var(--ink);background:var(--bg);
    display:flex;align-items:center;justify-content:center;
    padding:32px 20px;
    position:relative;
  }
  body::before{
    content:"";position:fixed;inset:0;z-index:-1;
    background-image:url("${ctx}/img/bg-blossom.jpg");
    background-size:cover;background-position:center 30%;
    opacity:.62;
  }
  body::after{
    content:"";position:fixed;inset:0;z-index:-1;
    background:linear-gradient(180deg,rgba(250,247,241,.55),rgba(250,247,241,.86));
  }

  .panel{
    width:100%;max-width:410px;
    background:#fffdfa;border:1px solid var(--line);border-radius:16px;
    padding:38px 36px 32px;
    box-shadow:0 28px 60px -42px rgba(51,41,31,.7);
  }
  .brand{text-align:center;margin-bottom:28px;}
  .brand .cn{font-size:21px;letter-spacing:6px;font-weight:600;}
  .brand .en{display:block;margin-top:7px;font-size:10px;letter-spacing:3px;color:var(--gold);text-transform:uppercase;}

  .tabs{
    display:flex;border-bottom:1px solid var(--line);margin-bottom:26px;
  }
  .tab{
    flex:1;text-align:center;padding:0 0 14px;
    font-size:14px;letter-spacing:2px;color:var(--ink-3);
    cursor:pointer;position:relative;transition:color .2s;user-select:none;
  }
  .tab::after{
    content:"";position:absolute;left:50%;transform:translateX(-50%);
    bottom:-1px;width:0;height:2px;background:var(--gold);transition:width .24s;
  }
  .tab.on{color:var(--ink);font-weight:600;}
  .tab.on::after{width:100%;}

  .field{margin-bottom:18px;}
  .field label{
    display:block;font-size:12.5px;color:var(--ink-2);letter-spacing:1px;
    margin-bottom:8px;
  }
  .field label i{color:#b4533f;font-style:normal;margin-left:3px;}
  .field input{
    width:100%;height:46px;padding:0 14px;
    border:1px solid var(--line);border-radius:9px;
    background:#fdfbf7;color:var(--ink);
    font-size:14px;font-family:inherit;
    outline:none;transition:border-color .2s, background .2s;
  }
  .field input::placeholder{color:#bdb1a2;font-size:13px;}
  .field input:focus{border-color:var(--gold);background:#fff;}
  .field input.err{border-color:#c9705a;background:#fdf6f4;}

  .roles{display:flex;gap:10px;}
  .role{
    flex:1;text-align:center;padding:11px 0;
    border:1px solid var(--line);border-radius:9px;background:#fdfbf7;
    font-size:13px;color:var(--ink-2);letter-spacing:1px;
    cursor:pointer;transition:.2s;user-select:none;
  }
  .role:hover{border-color:#d6c6b0;}
  .role.on{background:var(--ink);border-color:var(--ink);color:#f8f4ec;}

  .hint{
    font-size:12px;color:#b4533f;letter-spacing:.5px;
    min-height:18px;margin:-6px 0 12px;line-height:1.6;
  }
  .hint.ok{color:#2f5340;}

  .submit{
    width:100%;height:48px;border:0;border-radius:999px;
    background:var(--ink);color:#f9f5ed;
    font-size:14.5px;letter-spacing:3px;font-family:inherit;
    cursor:pointer;transition:background .2s, transform .2s;
  }
  .submit:hover{background:#4a3d2e;}
  .submit:active{transform:scale(.99);}

  .foot{
    margin-top:22px;display:flex;justify-content:space-between;
    font-size:12.5px;color:var(--ink-3);
  }
  .foot a{color:var(--ink-3);text-decoration:none;transition:color .2s;}
  .foot a:hover{color:var(--gold-d);}

  @media (max-width:460px){
    .panel{padding:30px 22px 24px;border-radius:14px;}
    .brand .cn{font-size:19px;letter-spacing:4px;}
  }
</style>
</head>
<body>

<div class="panel">
  <div class="brand">
    <div class="cn">彼雅妆造</div>
    <span class="en">Biya Studio</span>
  </div>

  <div class="tabs">
    <div class="tab ${mode eq 'reg' ? '' : 'on'}" id="tabLogin" onclick="switchMode('login')">登录</div>
    <div class="tab ${mode eq 'reg' ? 'on' : ''}" id="tabReg" onclick="switchMode('reg')">注册</div>
  </div>

  <%-- 已登录提示：会话里已经有用户时给个直达入口 --%>
  <c:if test="${not empty sessionScope.loginUser}">
    <div class="hint ok">
      当前已登录：<c:out value="${sessionScope.loginUser.username}"/>
      （<c:out value="${sessionScope.loginUser.roleName}"/>），可直接
      <a href="${ctx}/index.jsp">回首页</a>
    </div>
  </c:if>

  <%-- 错误提示：Servlet forward 回来时通过 request 域的 error 显示 --%>
  <c:if test="${not empty error}">
    <div class="hint"><c:out value="${error}"/></div>
  </c:if>

  <%-- ================= 登录表单 ================= --%>
  <form id="loginForm" method="post" action="${ctx}/login"
        style="${mode eq 'reg' ? 'display:none;' : ''}">
    <div class="field">
      <label>账号<i>*</i></label>
      <input name="username" type="text" placeholder="4 到 20 个字符"
             value="<c:out value='${username}'/>" autocomplete="username" required>
    </div>
    <div class="field">
      <label>密码<i>*</i></label>
      <input name="password" type="password" placeholder="6 到 20 位"
             autocomplete="current-password" required>
    </div>
    <button class="submit" type="submit">登 录</button>
  </form>

  <%-- ================= 注册表单 ================= --%>
  <form id="regForm" method="post" action="${ctx}/register"
        style="${mode eq 'reg' ? '' : 'display:none;'}">
    <div class="field">
      <label>账号<i>*</i></label>
      <input name="username" type="text" placeholder="4 到 20 个字符"
             value="<c:out value='${username}'/>" autocomplete="username" required>
    </div>
    <div class="field">
      <label>密码<i>*</i></label>
      <input name="password" type="password" placeholder="6 到 20 位"
             autocomplete="new-password" required>
    </div>
    <div class="field">
      <label>手机号<i>*</i></label>
      <input name="phone" type="tel" placeholder="11 位手机号，用来联系到店"
             value="<c:out value='${phone}'/>" autocomplete="tel" required>
    </div>
    <div class="field">
      <label>身份</label>
      <div class="roles">
        <div class="role on" data-role="1" onclick="pickRole(this)">顾客</div>
        <div class="role" data-role="2" onclick="pickRole(this)">化妆师</div>
      </div>
      <input type="hidden" name="role" id="roleInput" value="1">
    </div>
    <button class="submit" type="submit">注 册</button>
  </form>

  <div class="foot">
    <a href="${ctx}/index.jsp">返回首页</a>
    <a href="${ctx}/dev.jsp">接口调试</a>
  </div>
</div>

<script>
  function switchMode(m){
    document.getElementById("tabLogin").classList.toggle("on", m === "login");
    document.getElementById("tabReg").classList.toggle("on", m === "reg");
    document.getElementById("loginForm").style.display = m === "login" ? "block" : "none";
    document.getElementById("regForm").style.display = m === "reg" ? "block" : "none";
  }

  function pickRole(el){
    document.querySelectorAll(".role").forEach(function(r){ r.classList.remove("on"); });
    el.classList.add("on");
    document.getElementById("roleInput").value = el.dataset.role;
  }
</script>
</body>
</html>
