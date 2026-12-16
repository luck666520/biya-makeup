/* 彼雅妆造 · 账号菜单
   各页面只要在 </body> 前引入本文件，右上角用户名就会变成可点的菜单，
   里面放「退出登录」和「切换账号」。 */
(function(){
  var token = localStorage.getItem("yb_token");
  var user = null;
  try{ user = JSON.parse(localStorage.getItem("yb_user") || "null"); }catch(e){}
  if(!token || !user) return;

  function clear(){
    localStorage.removeItem("yb_token");
    localStorage.removeItem("yb_user");
  }

  function buildMenu(compact){
    var wrap = document.createElement("span");
    wrap.className = "acct" + (compact ? " acct-mini" : "");
    wrap.innerHTML =
      '<span class="acct-t" tabindex="0" role="button" aria-haspopup="true" aria-expanded="false">'
      + (compact ? '' : '账号 ') + '<b>▾</b></span>'
      + '<span class="acct-menu" role="menu">'
      +   '<span class="acct-who">' + esc(user.username || "") + ' · ' + esc(user.roleName || "") + '</span>'
      +   '<a href="/my.jsp">我的订单</a>'
      +   '<a href="/avatar.jsp">角色档案</a>'
      +   '<a href="/custom.jsp">定制需求</a>'
      +   ((user.role === 2 || user.role === 3)
          ? '<a href="/admin.jsp">订单管理</a><a href="/goods.jsp">商品维护</a>' : '')
      +   '<i></i>'
      +   '<a href="#" data-yb="switch">切换账号</a>'
      +   '<a href="#" data-yb="logout" class="danger">退出登录</a>'
      + '</span>';
    return wrap;
  }

  function esc(s){
    return String(s == null ? "" : s)
      .replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
  }

  function mount(){
    /* 优先挂在已经显示用户名的那个文字元素上 */
    var host = null;
    var nodes = document.querySelectorAll("header *");
    for(var i = 0; i < nodes.length; i++){
      var el = nodes[i];
      if(el.children.length === 0){
        var t = (el.textContent || "").trim();
        if(t === user.username || t.indexOf(user.username + " ·") === 0 || t === (user.username || "") + ""){
          host = el;
          break;
        }
      }
    }

    var wrap = buildMenu(!!host);
    if(host && host.parentNode){
      /* 挨着用户名放；遇到「· 管理员」这种连写的文本就跳过，别把一句话拆断 */
      var ref = host.nextSibling;
      while(ref && ref.nodeType === 3 && /^\s*·/.test(ref.textContent)){
        ref = ref.nextSibling;
      }
      host.parentNode.insertBefore(wrap, ref);
      host.style.cursor = "pointer";
    }else{
      /* 找不到就把菜单放在顶栏最右边 */
      var bar = document.querySelector("header .nav, header nav, .nav, .nav-right");
      if(!bar){
        wrap.classList.add("acct-fixed");
        document.body.appendChild(wrap);
      }else{
        bar.appendChild(wrap);
      }
    }

    var trigger = wrap.querySelector(".acct-t");
    var menu = wrap.querySelector(".acct-menu");

    function close(){
      wrap.classList.remove("open");
      trigger.setAttribute("aria-expanded", "false");
    }
    function toggle(){
      var on = wrap.classList.toggle("open");
      trigger.setAttribute("aria-expanded", on ? "true" : "false");
    }

    trigger.addEventListener("click", function(e){ e.stopPropagation(); toggle(); });
    /* 点用户名本身也能开。原来绑在用户名上的跳转要让给菜单，菜单里有「我的订单」 */
    if(host){
      if(host.onclick){ host.onclick = null; }
      host.addEventListener("click", function(e){ e.stopPropagation(); toggle(); });
      host.setAttribute("role", "button");
      host.setAttribute("tabindex", "0");
      host.addEventListener("keydown", function(e){
        if(e.key === "Enter" || e.key === " "){ e.preventDefault(); toggle(); }
      });
    }
    trigger.addEventListener("keydown", function(e){
      if(e.key === "Enter" || e.key === " "){ e.preventDefault(); toggle(); }
      if(e.key === "Escape"){ close(); }
    });
    menu.addEventListener("click", function(e){
      var a = e.target.closest("[data-yb]");
      if(!a) return;
      e.preventDefault();
      close();
      if(a.dataset.yb === "logout"){
        clear();
        location.href = "/";
      }else{
        clear();
        location.href = "/login.jsp";
      }
    });
    document.addEventListener("click", function(e){
      if(!wrap.contains(e.target)) close();
    });
    document.addEventListener("keydown", function(e){
      if(e.key === "Escape") close();
    });

    /* 带 #acct 直接展开，方便演示和截图 */
    if(location.hash === "#acct"){ wrap.classList.add("open"); }
  }

  if(document.readyState === "loading"){
    document.addEventListener("DOMContentLoaded", mount);
  }else{
    mount();
  }
})();
