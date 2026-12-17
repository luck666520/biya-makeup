<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    Object codeObj = request.getAttribute("jakarta.servlet.error.status_code");
    int code = codeObj == null ? 404 : Integer.parseInt(codeObj.toString());
    Object uriObj = request.getAttribute("jakarta.servlet.error.request_uri");
    String uri = uriObj == null ? "" : uriObj.toString();
    boolean is404 = code == 404;
    request.setAttribute("errCode", code);
    request.setAttribute("errUri", uri);
    request.setAttribute("errTitle", is404 ? "这个页面不在了" : "店里出了点状况");
    request.setAttribute("errDesc", is404
            ? "地址可能写错了，或者这个页面已经被收起来。回首页重新挑一套妆造吧。"
            : "服务端处理这次请求时出了错，已经记下来了。稍后再试，或者直接回首页。");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>${errCode} · 彼雅妆造</title>
    <link rel="stylesheet" href="/css/brand.css">
    <style>
        *{box-sizing:border-box;margin:0;padding:0;}
        body{
            min-height:100vh;display:flex;align-items:center;justify-content:center;
            background:var(--bg,#faf7f1);color:var(--ink,#33291f);
            font-family:"PingFang SC","Microsoft YaHei",-apple-system,sans-serif;
            padding:24px;
        }
        .wrap{max-width:520px;width:100%;text-align:center;}
        .brand{
            font-size:13px;letter-spacing:6px;color:var(--gold,#a8815a);
            margin-bottom:34px;
        }
        .code{
            font-size:96px;line-height:1;font-weight:600;letter-spacing:4px;
            color:var(--gold-l,#e8dcc8);
            position:relative;
        }
        .code span{
            position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);
            font-size:14px;letter-spacing:3px;color:var(--gold-d,#8c6844);
            white-space:nowrap;
        }
        h1{font-size:22px;font-weight:600;letter-spacing:1px;margin:22px 0 12px;}
        p.desc{font-size:14px;line-height:1.9;color:var(--ink-2,#6f6355);margin-bottom:30px;}
        .acts{display:flex;gap:12px;justify-content:center;flex-wrap:wrap;}
        .btn{
            display:inline-block;padding:11px 26px;border-radius:999px;
            font-size:14px;letter-spacing:1px;text-decoration:none;cursor:pointer;
            border:1px solid var(--gold,#a8815a);color:#fff;background:var(--gold,#a8815a);
            transition:.2s;
        }
        .btn:hover{background:var(--gold-d,#8c6844);border-color:var(--gold-d,#8c6844);}
        .btn.ghost{background:transparent;color:var(--gold-d,#8c6844);}
        .btn.ghost:hover{background:rgba(168,129,90,.08);color:var(--gold-d,#8c6844);}
        .meta{
            margin-top:38px;padding-top:18px;border-top:1px solid var(--line,#e7ded1);
            font-size:12px;line-height:2;color:var(--ink-3,#9c9083);word-break:break-all;
        }
    </style>
</head>
<body>
<div class="wrap">
    <div class="brand">彼 雅 妆 造</div>
    <div class="code">${errCode}<span>HTTP ${errCode}</span></div>
    <h1>${errTitle}</h1>
    <p class="desc">${errDesc}</p>
    <div class="acts">
        <a class="btn" href="/">回首页</a>
        <a class="btn ghost" href="javascript:history.back()">返回上一页</a>
        <a class="btn ghost" href="/clothes-list.jsp">看看服装</a>
    </div>
    <div class="meta">
        出错的地址：<c:out value="${errUri}"/><br>
        如果你是在调试接口，请确认地址是否为 /api/ 开头，且请求头带了 Authorization: Bearer &lt;token&gt;。
    </div>
</div>
</body>
</html>
